import 'package:flutter/material.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_typography.dart';

enum PasswordStrength {
  empty,
  weak,
  fair,
  good,
  strong,
  excellent;

  String get label => switch (this) {
        empty => '',
        weak => 'Weak',
        fair => 'Fair',
        good => 'Good',
        strong => 'Strong',
        excellent => 'Excellent',
      };

  Color get color => switch (this) {
        empty => Colors.transparent,
        weak => AppColors.strengthWeak,
        fair => AppColors.strengthFair,
        good => AppColors.strengthGood,
        strong => AppColors.strengthStrong,
        excellent => AppColors.strengthExcellent,
      };

  double get progress => switch (this) {
        empty => 0,
        weak => 0.2,
        fair => 0.4,
        good => 0.6,
        strong => 0.8,
        excellent => 1.0,
      };
}

/// Estimates password strength locally (no external service).
PasswordStrength estimatePasswordStrength(String password) {
  if (password.isEmpty) return PasswordStrength.empty;
  if (password.length < 8) return PasswordStrength.weak;

  var score = 0;
  if (password.length >= 12) score++;
  if (password.length >= 16) score++;
  if (password.length >= 20) score++;
  if (password.contains(RegExp('[a-z]'))) score++;
  if (password.contains(RegExp('[A-Z]'))) score++;
  if (password.contains(RegExp('[0-9]'))) score++;
  if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>\-_=+\[\]\\;/~`]'))) {
    score++;
  }
  // Penalize repetitive patterns
  if (RegExp(r'(.)\1{2,}').hasMatch(password)) score--;
  // Penalize sequential characters
  if (RegExp(r'(abc|bcd|cde|123|234|345|qwe|wer|asd)', caseSensitive: false)
      .hasMatch(password)) {
    score--;
  }

  if (score <= 2) return PasswordStrength.weak;
  if (score <= 3) return PasswordStrength.fair;
  if (score <= 4) return PasswordStrength.good;
  if (score <= 5) return PasswordStrength.strong;
  return PasswordStrength.excellent;
}

/// A visual password strength indicator bar with label.
class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
  });

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    if (strength == PasswordStrength.empty) {
      return const SizedBox(height: 24);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Animated bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 4,
            child: LinearProgressIndicator(
              value: strength.progress,
              backgroundColor: strength.color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation(strength.color),
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Label
        Text(
          strength.label,
          style: AppTypography.labelSmall.copyWith(
            color: strength.color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
