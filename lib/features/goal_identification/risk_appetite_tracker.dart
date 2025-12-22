import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'risk_appetite_tracker/models.dart';
import 'risk_appetite_tracker/scoring_service.dart';
import '../../shared/section_card.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/print_service.dart';
import '../../widgets/calculator_disclaimer.dart';
import '../../widgets/goal_importance_info_icon.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color successGreen = Color(0xFF10B981);
const Color warningOrange = Color(0xFFF59E0B);
const Color errorRed = Color(0xFFEF4444);
const Color riskPurple = Color(0xFF8B5CF6);

class RiskAppetiteTrackerScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const RiskAppetiteTrackerScreen({super.key, this.clientId});

  @override
  ConsumerState<RiskAppetiteTrackerScreen> createState() => _RiskAppetiteTrackerScreenState();
}

class _RiskAppetiteTrackerScreenState extends ConsumerState<RiskAppetiteTrackerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final List<GlobalKey> _questionKeys = List.generate(10, (index) => GlobalKey());
  bool _isSaving = false;
  String? _clientId;
  Client? _selectedClient;
  
  // Track answers for each question (1-10)
  List<RiskAnswer?> _answers = List.filled(10, null);
  RiskResult? _lastResult;

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
    _loadClientData();
    _loadLastScore();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadClientData() async {
    if (_clientId == null) return;
    
    try {
      final clients = await ref.read(clientsProvider.future);
      final client = clients.firstWhere(
        (c) => c.id == _clientId,
        orElse: () => throw Exception('Client not found'),
      );
      setState(() {
        _selectedClient = client;
      });
    } catch (e) {
      debugPrint('Error loading client data: $e');
    }
  }

  Future<void> _loadLastScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastScoreJson = prefs.getString('risk_appetite_last_score');
      if (lastScoreJson != null) {
        // Parse and set last result if needed
        debugPrint('Last score loaded: $lastScoreJson');
      }
    } catch (e) {
      debugPrint('Error loading last score: $e');
    }
  }

  Future<void> _saveLastScore(RiskResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('risk_appetite_last_score', result.toJson().toString());
    } catch (e) {
      debugPrint('Error saving last score: $e');
    }
  }

  void _selectAnswer(int questionId, String choice) {
    setState(() {
      _answers[questionId - 1] = RiskAnswer(
        qId: questionId,
        choice: choice,
        points: RiskScoringService.getPointsForChoice(choice),
      );
    });
    
    // Auto-scroll to next question if not the last one
    if (questionId < 10) {
      Future.delayed(const Duration(milliseconds: 300), () {
        final nextQuestionKey = _questionKeys[questionId]; // questionId is already the next index (0-based)
        final context = nextQuestionKey.currentContext;
        if (context != null) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            alignment: 0.1, // Position the next question near the top (10% from top)
          );
        }
      });
    }
  }

  void _clearAll() {
    setState(() {
      _answers = List.filled(10, null);
      _lastResult = null;
    });
  }

  Future<void> _submitAssessment() async {
    if (!RiskScoringService.isComplete(_answers)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all questions before submitting'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final clientName = _selectedClient?.name ?? 'Unknown Client';
    final result = RiskScoringService.createResult(
      answers: _answers.cast<RiskAnswer>(),
      clientName: clientName,
    );

    setState(() {
      _lastResult = result;
    });

    _saveLastScore(result);
    
    // Automatically update client's risk profile without confirmation
    await _saveResults(result);
  }


  Future<void> _saveResults(RiskResult result) async {
    if (_clientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client to save results')),
      );
      return;
    }
    
    setState(() => _isSaving = true);
    
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      final now = DateTime.now();
      
      // Save the risk assessment as a used tool
      final usedTool = UsedTool(
        id: now.millisecondsSinceEpoch.toString(),
        clientId: _clientId!,
        type: ToolType.risk,
        date: now,
        notes: 'Risk Appetite Assessment',
        results: result.toJson(),
      );
      
      await supabaseService.addUsedTool(_clientId!, usedTool);
      
      // Update the client's risk profile based on the assessment result
      if (_selectedClient != null) {
        final updatedRiskProfile = RiskScoringService.mapToRiskProfile(result.category);
        final updatedClient = _selectedClient!.copyWith(riskProfile: updatedRiskProfile);
        
        await supabaseService.updateClient(updatedClient);
        
        // Refresh the client data
        ref.invalidate(clientsProvider);
        ref.invalidate(clientUsedToolsProvider(_clientId!));
        
        // Update local state
        setState(() {
          _selectedClient = updatedClient;
        });
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Risk assessment completed! ${_selectedClient?.name}\'s risk profile automatically updated to ${result.category}'),
            backgroundColor: Colors.green.shade600,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving assessment: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _copyResult() {
    if (_lastResult == null) return;
    
    final resultText = '''
Risk Appetite Assessment Result
Client: ${_lastResult!.clientName}
Total Score: ${_lastResult!.totalScore}/50
Category: ${_lastResult!.category}
Date: ${_lastResult!.assessmentDate.toString().split(' ')[0]}
''';
    
    Clipboard.setData(ClipboardData(text: resultText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Result copied to clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _printResults() async {
    if (_lastResult == null) return;
    
    try {
      final clientName = _selectedClient?.name ?? 'General Client';
      final categoryDetails = RiskScoringService.getCategoryDetails(_lastResult!.category);
      
      final inputs = {
        'Assessment Date': _lastResult!.assessmentDate.toString().split(' ')[0],
        'Client Name': clientName,
        'Total Questions Answered': '10',
        'Assessment Type': 'Risk Appetite Assessment',
      };

      final results = {
        'Total Score': '${_lastResult!.totalScore}/50',
        'Risk Category': _lastResult!.category,
        'Risk Level': categoryDetails.description,
        'Score Percentage': '${(_lastResult!.totalScore / 50 * 100).toStringAsFixed(1)}%',
      };

      // Create detailed answers breakdown
      final answersData = <Map<String, dynamic>>[];
      for (int i = 0; i < _answers.length; i++) {
        final answer = _answers[i];
        if (answer != null) {
          answersData.add({
            'Question': 'Q${answer.qId}',
            'Answer': answer.choice,
            'Points': '${answer.points}',
          });
        }
      }

      await PrintService.printCalculatorResults(
        title: 'Risk Appetite Assessment',
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: answersData,
        description: 'Comprehensive risk appetite assessment showing investment risk tolerance, category classification, and detailed question responses.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Risk appetite assessment results printed successfully!'),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error printing results: $e'),
            backgroundColor: errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        title: const Text(
          'Risk Appetite Assessment',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: deepBlue,
          ),
        ),
        centerTitle: false,
        actions: [
          if (_clientId != null)
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryGold, primaryGold.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primaryGold.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.account_circle, color: Colors.white, size: 24),
                onPressed: () => context.push('/clients/$_clientId?returnRoute=risk-appetite-tracker'),
                tooltip: 'View Client Profile',
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
          if (_lastResult != null)
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: _copyResult,
                style: ElevatedButton.styleFrom(
                  backgroundColor: riskPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copy Result'),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInfinityHeader(),
              const SizedBox(height: 16),
              const CalculatorDisclaimer(),
              const SizedBox(height: 24),
              _buildClientHeader(),
              const SizedBox(height: 24),
              _buildProgressSection(),
              const SizedBox(height: 24),
              _buildQuestionsSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
              if (_lastResult != null) ...[
                const SizedBox(height: 24),
                _buildResultSection(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfinityHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue.withOpacity(0.1), riskPurple.withOpacity(0.1)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: deepBlue.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.all_inclusive,
            color: deepBlue.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'INFINITY',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: deepBlue.withOpacity(0.8),
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientHeader() {
    if (_selectedClient == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warningOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.info, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'No client selected. Assessment will be saved as "Unknown Client".',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: deepBlue,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: riskPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedClient!.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                if (_selectedClient!.email != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _selectedClient!.email!,
                    style: TextStyle(
                      fontSize: 14,
                      color: subtleGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: successGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.psychology,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    final progress = RiskScoringService.getProgress(_answers);
    final answeredCount = _answers.where((answer) => answer != null).length;
    final totalScore = _answers
        .where((answer) => answer != null)
        .fold(0, (sum, answer) => sum + answer!.points);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: riskPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.analytics, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              const Text(
                'Assessment Progress',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildProgressStat('Questions Answered', '$answeredCount/10', riskPurple),
              _buildProgressStat('Current Score', '$totalScore/50', primaryGold),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: subtleGrey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: progress == 1.0 
                        ? [successGreen, successGreen.withOpacity(0.8)]
                        : [riskPurple, riskPurple.withOpacity(0.8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            progress == 1.0 
                ? 'Assessment Complete! 🎉'
                : 'Keep going! ${10 - answeredCount} questions remaining.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: progress == 1.0 ? successGreen : subtleGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: subtleGrey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsSection() {
    return Stack(
      children: [
        Column(
          children: RiskTrackerConstants.questions.asMap().entries.map((entry) {
            final index = entry.key;
            final question = entry.value;
            return _buildQuestionCard(question, _questionKeys[index]);
          }).toList(),
        ),
        const GoalImportanceInfoIcon(toolName: 'risk_appetite'),
      ],
    );
  }

  Widget _buildQuestionCard(RiskQuestion question, GlobalKey key) {
    final currentAnswer = _answers[question.id - 1];
    
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: riskPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Q${question.id}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: riskPurple,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Question ${question.id}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            question.text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: deepBlue,
            ),
          ),
          const SizedBox(height: 20),
          ...question.choices.entries.map((entry) {
            final isSelected = currentAnswer?.choice == entry.key;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _selectAnswer(question.id, entry.key),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? riskPurple.withOpacity(0.1)
                        : softWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? riskPurple
                          : subtleGrey.withOpacity(0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? riskPurple : subtleGrey,
                            width: 2,
                          ),
                          color: isSelected ? riskPurple : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${entry.key}. ${entry.value}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? riskPurple : deepBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _clearAll,
              icon: const Icon(Icons.clear_all, size: 18),
              label: const Text('Clear All'),
              style: OutlinedButton.styleFrom(
                foregroundColor: errorRed,
                side: BorderSide(color: errorRed),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _submitAssessment,
              icon: const Icon(Icons.assessment, size: 18),
              label: const Text('Submit Assessment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: riskPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    if (_lastResult == null) return const SizedBox.shrink();
    
    final categoryDetails = RiskScoringService.getCategoryDetails(_lastResult!.category);
    final color = Color(int.parse(categoryDetails.color));
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: successGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.psychology, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Assessment Result',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _printResults(),
                  icon: const Icon(Icons.print, color: deepBlue, size: 24),
                  tooltip: 'Print Results',
                ),
              ],
            ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        categoryDetails.icon,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _lastResult!.category,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Score: ${_lastResult!.totalScore}/50',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: color.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  categoryDetails.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: deepBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copyResult,
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy Result'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: riskPurple,
                    side: BorderSide(color: riskPurple),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _clearAll(),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retake Assessment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: successGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
