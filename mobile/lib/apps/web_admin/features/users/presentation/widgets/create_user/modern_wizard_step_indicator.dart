import 'package:flutter/material.dart';

/// A modern, professional step indicator for wizards featuring gradient accents,
/// smooth animations, and responsive design.
class ModernWizardStepIndicator extends StatelessWidget {
  final int currentStep;
  final List<String> stepLabels;
  final VoidCallback? onStepTapped;

  const ModernWizardStepIndicator({
    super.key,
    required this.currentStep,
    required this.stepLabels,
    this.onStepTapped,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 600;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 32,
            vertical: isCompact ? 16 : 24,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < stepLabels.length; i++) ...[
                Expanded(
                  child: _StepItem(
                    stepNumber: i + 1,
                    label: stepLabels[i],
                    isActive: i == currentStep,
                    isCompleted: i < currentStep,
                    isCompact: isCompact,
                    scheme: scheme,
                    textTheme: textTheme,
                  ),
                ),
                if (i < stepLabels.length - 1)
                  _ConnectorLine(
                    isCompleted: i < currentStep,
                    scheme: scheme,
                    isCompact: isCompact,
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StepItem extends StatelessWidget {
  final int stepNumber;
  final String label;
  final bool isActive;
  final bool isCompleted;
  final bool isCompact;
  final ColorScheme scheme;
  final TextTheme textTheme;

  const _StepItem({
    required this.stepNumber,
    required this.label,
    required this.isActive,
    required this.isCompleted,
    required this.isCompact,
    required this.scheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    final primaryGradient = LinearGradient(
      colors: [scheme.primary, scheme.primary.withValues(alpha: 0.7)],
    );

    final completedGradient = const LinearGradient(
      colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Circle indicator
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: isCompact ? 40 : 48,
          height: isCompact ? 40 : 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isCompleted
                ? completedGradient
                : (isActive ? primaryGradient : null),
            color: isActive || isCompleted
                ? null
                : scheme.surfaceContainerHighest,
            border: Border.all(
              color: isActive
                  ? scheme.primary
                  : (isCompleted
                      ? const Color(0xFF4CAF50)
                      : scheme.outlineVariant),
              width: isActive ? 3 : 2,
            ),
            boxShadow: isActive || isCompleted
                ? [
                    BoxShadow(
                      color: (isCompleted
                              ? const Color(0xFF4CAF50)
                              : scheme.primary)
                          .withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: isCompleted
                ? Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: isCompact ? 20 : 24,
                  )
                : Text(
                    '$stepNumber',
                    style: textTheme.titleMedium?.copyWith(
                      color: isActive ? Colors.white : scheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: isCompact ? 16 : 18,
                    ),
                  ),
          ),
        ),

        if (!isCompact) ...[
          const SizedBox(height: 12),
          // Label
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: isActive
                  ? scheme.primary
                  : (isCompleted ? const Color(0xFF4CAF50) : scheme.outline),
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

class _ConnectorLine extends StatelessWidget {
  final bool isCompleted;
  final ColorScheme scheme;
  final bool isCompact;

  const _ConnectorLine({
    required this.isCompleted,
    required this.scheme,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: isCompact ? 0 : 32,
          left: 8,
          right: 8,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: isCompleted
                ? const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                  )
                : null,
            color: isCompleted ? null : scheme.outlineVariant,
          ),
        ),
      ),
    );
  }
}
