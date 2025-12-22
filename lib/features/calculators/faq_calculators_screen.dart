import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'models/calculator_models.dart';
import 'services/xirr_calculator_service.dart';
import 'services/sip_delay_calculator_service.dart';
import 'widgets/xirr_calculator_widget.dart';
import 'widgets/sip_delay_calculator_widget.dart';
import 'widgets/sip_calculator_widget.dart';
import '../../widgets/calculator_disclaimer.dart';

class FAQCalculatorsScreen extends StatefulWidget {
  const FAQCalculatorsScreen({super.key});

  @override
  State<FAQCalculatorsScreen> createState() => _FAQCalculatorsScreenState();
}

class _FAQCalculatorsScreenState extends State<FAQCalculatorsScreen> with TickerProviderStateMixin {
  int? _expandedIndex;
  late AnimationController _headerAnimationController;
  late Animation<double> _headerAnimation;

  @override
  void initState() {
    super.initState();
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    
    _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _headerAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    super.dispose();
  }

  final List<FAQItem> _faqs = [
    FAQItem(
      question: 'What is SIP (Systematic Investment Plan)?',
      answer: 'SIP is a disciplined investment approach where you invest a fixed amount regularly (monthly/quarterly) '
          'in mutual funds. It leverages rupee cost averaging and the power of compounding to build long-term wealth.\n\n'
          'The SIP Calculator below helps you estimate the maturity value of your recurring investments, '
          'showing total invested amount, estimated returns, and future value with visual charts.',
      calculatorType: CalculatorType.sip,
    ),
    FAQItem(
      question: 'What is XIRR and how can I calculate it for my insurance-cum-investment plan?',
      answer: 'XIRR (Extended Internal Rate of Return) measures the actual annualized return on irregular '
          'cashflows — perfect for policies with periodic payments and lump-sum maturity or annuity payouts. '
          'It helps compare traditional insurance plans, ULIPs, and other hybrid instruments with mutual funds or SIPs.\n\n'
          'The calculator below allows you to input your premium payments, inflow schedule, maturity benefits, '
          'and bonuses, to determine your true effective annual return (XIRR %).',
      calculatorType: CalculatorType.xirr,
    ),
    FAQItem(
      question: 'What is the SIP Delay Calculator and how can it help me?',
      answer: 'The SIP Delay Calculator quantifies how much wealth you lose when you postpone your SIP investment '
          'by a few months or years. Even a short delay can have a massive compounding impact over time.\n\n'
          'It uses compound interest mathematics to compare Wealth if started now vs Wealth if delayed.',
      calculatorType: CalculatorType.sipDelay,
    ),
    FAQItem(
      question: 'Why are these calculators important?',
      answer: 'These calculators empower investors to make informed, data-backed decisions. '
          'The SIP Calculator helps plan investments and set realistic goals, '
          'the XIRR Calculator clarifies the real return from hybrid insurance products, '
          'and the SIP Delay Calculator highlights opportunity loss due to procrastination.\n\n'
          'By using these tools, you can educate yourself and visualize returns to act faster with confidence.',
      calculatorType: CalculatorType.none,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: const Text('Financial Calculators & FAQ'),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFF8F9FF),
              Colors.white,
              const Color(0xFFF0F4FF),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Disclaimer Section
            const CalculatorDisclaimer(),
            
            const SizedBox(height: 24),
            
            // Header Section
            _buildHeader(),
            
            const SizedBox(height: 24),
            
            // FAQ Cards
            ..._faqs.asMap().entries.map((entry) {
              final index = entry.key;
              final faq = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildFAQCard(faq, index),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: _headerAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xFF6366F1), const Color(0xFF8B5CF6), _headerAnimation.value)!,
                Color.lerp(const Color(0xFF8B5CF6), const Color(0xFFEC4899), _headerAnimation.value)!,
                Color.lerp(const Color(0xFFEC4899), const Color(0xFF6366F1), _headerAnimation.value)!,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withOpacity(0.4),
                blurRadius: 30,
                spreadRadius: 0,
                offset: const Offset(0, 15),
              ),
              BoxShadow(
                color: const Color(0xFFEC4899).withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 44,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 24),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Financial Calculators',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Make informed decisions with real-time calculations',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFAQCard(FAQItem faq, int index) {
    final isExpanded = _expandedIndex == index;
    
    return Card(
      elevation: isExpanded ? 12 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isExpanded 
            ? _getCalculatorColor(faq.calculatorType).withOpacity(0.5)
            : Colors.grey.shade200,
          width: isExpanded ? 2.5 : 1,
        ),
      ),
      shadowColor: _getCalculatorColor(faq.calculatorType).withOpacity(0.3),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isExpanded 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _getCalculatorColor(faq.calculatorType).withOpacity(0.05),
                  Colors.white,
                ],
              )
            : null,
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _expandedIndex = isExpanded ? null : index;
                });
              },
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _getCalculatorColor(faq.calculatorType).withOpacity(0.2),
                            _getCalculatorColor(faq.calculatorType).withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _getCalculatorColor(faq.calculatorType).withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _getCalculatorColor(faq.calculatorType).withOpacity(0.2),
                            blurRadius: 10,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        _getCalculatorIcon(faq.calculatorType),
                        color: _getCalculatorColor(faq.calculatorType),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        faq.question,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isExpanded 
                            ? _getCalculatorColor(faq.calculatorType)
                            : Colors.grey.shade800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: _getCalculatorColor(faq.calculatorType),
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),
            
            if (isExpanded) ...[
              Divider(
                height: 1,
                thickness: 1,
                color: _getCalculatorColor(faq.calculatorType).withOpacity(0.2),
              ),
              // Use LayoutBuilder for responsive design
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 900;
                  
                  if (isWide && faq.calculatorType != CalculatorType.none) {
                    // Two-column layout for wide screens
                    return Container(
                      padding: const EdgeInsets.all(22),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left: Answer (40% width)
                          Expanded(
                            flex: 4,
                            child: _buildAnswerSection(faq),
                          ),
                          const SizedBox(width: 24),
                          // Right: Calculator (60% width) with constrained height
                          Expanded(
                            flex: 6,
                            child: Container(
                              constraints: const BoxConstraints(maxHeight: 600),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _getCalculatorColor(faq.calculatorType).withOpacity(0.2),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SingleChildScrollView(
                                  child: _buildCalculator(faq.calculatorType),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Single column layout for narrow screens
                    return Container(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Compact answer section
                          _buildAnswerSection(faq),
                          
                          if (faq.calculatorType != CalculatorType.none) ...[
                            const SizedBox(height: 20),
                            // Calculator with constrained height
                            Container(
                              constraints: const BoxConstraints(maxHeight: 500),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _getCalculatorColor(faq.calculatorType).withOpacity(0.2),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SingleChildScrollView(
                                  child: _buildCalculator(faq.calculatorType),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerSection(FAQItem faq) {
    // Split answer into paragraphs for better visual structure
    final answerParts = faq.answer.split('\n\n');
    final hasMultipleParts = answerParts.length > 1;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Key points as chips (first paragraphs)
        if (hasMultipleParts) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: answerParts.take(answerParts.length - 1).where((part) => part.trim().isNotEmpty).map((part) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _getCalculatorColor(faq.calculatorType).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getCalculatorColor(faq.calculatorType).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: _getCalculatorColor(faq.calculatorType),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        part.trim(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _getCalculatorColor(faq.calculatorType),
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],
        
        // Main description in a compact card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Text(
            hasMultipleParts ? answerParts.last : faq.answer,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.grey.shade700,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalculator(CalculatorType type) {
    switch (type) {
      case CalculatorType.sip:
        return const SIPCalculatorWidget();
      case CalculatorType.xirr:
        return XIRRCalculatorWidget(
          onCalculate: (input) {
            final service = XIRRCalculatorService();
            return service.calculateXIRR(input);
          },
        );
      case CalculatorType.sipDelay:
        return SIPDelayCalculatorWidget(
          onCalculate: (input) {
            final service = SIPDelayCalculatorService();
            return service.calculateSIPDelay(input);
          },
        );
      case CalculatorType.none:
        return const SizedBox.shrink();
    }
  }

  IconData _getCalculatorIcon(CalculatorType type) {
    switch (type) {
      case CalculatorType.sip:
        return Icons.trending_up;
      case CalculatorType.xirr:
        return Icons.calculate;
      case CalculatorType.sipDelay:
        return Icons.access_time;
      case CalculatorType.none:
        return Icons.help_outline;
    }
  }

  Color _getCalculatorColor(CalculatorType type) {
    switch (type) {
      case CalculatorType.sip:
        return const Color(0xFF1E88E5);
      case CalculatorType.xirr:
        return const Color(0xFF10B981);
      case CalculatorType.sipDelay:
        return const Color(0xFFEF4444);
      case CalculatorType.none:
        return Colors.grey;
    }
  }
}




