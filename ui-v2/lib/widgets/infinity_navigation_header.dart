import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class InfinityNavigationHeader extends StatelessWidget {
  final String? currentRoute;
  
  const InfinityNavigationHeader({
    super.key,
    this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to main dashboard
        context.go('/dashboard');
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E3A8A).withOpacity(0.1), // deepBlue
              const Color(0xFFD4AF37).withOpacity(0.1), // primaryGold
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF1E3A8A).withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withOpacity(0.1),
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
              color: const Color(0xFF1E3A8A).withOpacity(0.8),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'INFINITY',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E3A8A).withOpacity(0.8),
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.home,
              color: const Color(0xFF1E3A8A).withOpacity(0.6),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}



































