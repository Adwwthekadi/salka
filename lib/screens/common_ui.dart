import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Small EN/عربي toggle used on auth & profile screens.
class LangToggle extends StatelessWidget {
  const LangToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final isAr = s.isAr;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.translate, color: AppTheme.textSub, size: 20),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('English'),
            selected: !isAr,
            showCheckmark: false,
            selectedColor: AppTheme.primary,
            labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: !isAr ? Colors.white : AppTheme.textMain),
            onSelected: (_) => app.setLocale(const Locale('en')),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('عربي'),
            selected: isAr,
            showCheckmark: false,
            selectedColor: AppTheme.primary,
            labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: isAr ? Colors.white : AppTheme.textMain),
            onSelected: (_) => app.setLocale(const Locale('ar')),
          ),
        ],
      ),
    );
  }
}
