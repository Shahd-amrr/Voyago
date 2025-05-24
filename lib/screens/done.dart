import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:voyago/theme.dart';

class DoneScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  const DoneScreen({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.SmokyWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with Done and Close icon
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 24.0,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Center(
                    child: Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: const Icon(Icons.close, size: 28),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Centered content
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green.withOpacity(0.1),
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 100,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.Fedora,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Finish button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 20.0,
              ),
              child: ElevatedButton(
                onPressed:
                    () => {
                      // context.pop(),
                      // context.pop(),
                      // context.pop(),
                      // context.pop(),
                      context.go('/'),
                    },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.Plum,
                  minimumSize: const Size.fromHeight(55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 10,
                  shadowColor: Colors.black38,
                ),
                child: const Text(
                  'Finish',
                  style: TextStyle(
                    color: AppColors.SmokyWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
