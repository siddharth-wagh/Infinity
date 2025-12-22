import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../marriage_calculator.dart';
import '../new_child_calculator.dart';
import '../child_marriage_calculator.dart';
import '../home_purchase_calculator.dart';
import '../vehicle_purchase_calculator.dart';
import '../vacation_calculator.dart';
import '../education_abroad_calculator.dart';
import '../business_startup_calculator.dart';
import '../../../widgets/calculator_disclaimer.dart';

// Premium color palette
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);

class LifestyleGoalCalculatorScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const LifestyleGoalCalculatorScreen({super.key, this.clientId});

  @override
  ConsumerState<LifestyleGoalCalculatorScreen> createState() => _LifestyleGoalCalculatorScreenState();
}

class _LifestyleGoalCalculatorScreenState extends ConsumerState<LifestyleGoalCalculatorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lifestyle Goal Calculators',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: deepBlue,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CalculatorDisclaimer(),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: primaryGold,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Icon(Icons.calculate, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Lifestyle Goal Calculators',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount;
                double childAspectRatio;
                
                if (constraints.maxWidth >= 1200) {
                  // Desktop: 4 columns
                  crossAxisCount = 4;
                  childAspectRatio = 1.4;
                } else if (constraints.maxWidth >= 768) {
                  // Tablet: 2 columns
                  crossAxisCount = 2;
                  childAspectRatio = 1.3;
                } else {
                  // Mobile: 1 column
                  crossAxisCount = 1;
                  childAspectRatio = 2.2;
                }
                
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: childAspectRatio,
                  children: [
                    _buildModernCalculatorCard(
                      'Marriage',
                      'Plan your wedding expenses',
                      Icons.favorite,
                      const Color(0xFFEC4899),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MarriageCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'New Child',
                      'Plan for your new child\'s future',
                      Icons.child_care,
                      const Color(0xFF10B981),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NewChildCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'Child\'s Marriage',
                      'Plan for your child\'s wedding',
                      Icons.family_restroom,
                      const Color(0xFF8B5CF6),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChildMarriageCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'Home Purchase',
                      'Calculate your home purchase goal',
                      Icons.home,
                      const Color(0xFF3B82F6),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomePurchaseCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'Vehicle Purchase',
                      'Plan for your vehicle purchase',
                      Icons.directions_car,
                      const Color(0xFFF59E0B),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VehiclePurchaseCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'Vacation',
                      'Plan your dream vacation',
                      Icons.flight,
                      const Color(0xFF14B8A6),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VacationCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'Education Abroad',
                      'Plan for education abroad',
                      Icons.school,
                      const Color(0xFF6366F1),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EducationAbroadCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                    _buildModernCalculatorCard(
                      'Business Startup',
                      'Plan your business startup',
                      Icons.business,
                      primaryGold,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BusinessStartupCalculatorScreen(clientId: widget.clientId),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernCalculatorCard(
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, color.withOpacity(0.02)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.black.withOpacity(0.06),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: color,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}












