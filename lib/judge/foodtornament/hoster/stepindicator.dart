import 'package:flutter/material.dart';

class StepIndicator extends StatelessWidget {
  final int currentStep;
  final List<String> stepLabels;
  final ValueChanged<int>? onStepTapped;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeTextColor;
  final Color inactiveTextColor;

  const StepIndicator({
    super.key,
    required this.currentStep,
    this.stepLabels = const ["Event Info", "Recipe", "Judging"],
    this.onStepTapped,
    this.activeColor = Colors.green,
    this.inactiveColor = Colors.grey,
    this.activeTextColor = Colors.white,
    this.inactiveTextColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(stepLabels.length, (index) {
          final isActive = index == currentStep;
          final isCompleted = index < currentStep;
          
          return GestureDetector(
            onTap: onStepTapped != null ? () => onStepTapped!(index) : null,
            child: Column(
              children: [
                // Step Number
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive || isCompleted ? activeColor : inactiveColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive ? activeColor.withOpacity(0.5) : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: isCompleted
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isActive ? activeTextColor : inactiveTextColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  ),
                ),
                const SizedBox(height: 8),
                // Step Label
                Text(
                  stepLabels[index],
                  style: TextStyle(
                    color: isActive ? activeColor : inactiveColor,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                // Connection Line (except for last step)
                if (index < stepLabels.length - 1)
                  Container(
                    width: 40,
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    color: index < currentStep ? activeColor : inactiveColor,
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}