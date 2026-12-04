import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'auth_screen.dart';
import 'common_ui.dart';

class OnboardingScreen extends StatefulWidget {
  final AppState app;
  const OnboardingScreen({super.key, required this.app});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _idx = 0;

  static const _icons = [Icons.explore, Icons.verified_user, Icons.navigation];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final pages = [
      (s.t('onboard1_title'), s.t('onboard1_body')),
      (s.t('onboard2_title'), s.t('onboard2_body')),
      (s.t('onboard3_title'), s.t('onboard3_body')),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TextButton(
                  onPressed: () => _goAuth(),
                  child: Text(s.t('skip'),
                      style: const TextStyle(color: AppTheme.textSub)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _page,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _idx = i),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(36),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_icons[i], size: 84, color: AppTheme.primary),
                      ),
                      const SizedBox(height: 36),
                      Text(pages[i].$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textMain)),
                      const SizedBox(height: 16),
                      Text(pages[i].$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 17, height: 1.5, color: AppTheme.textSub)),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _idx ? 26 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i == _idx ? AppTheme.primary : const Color(0xFFC9D6E6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              child: FilledButton(
                onPressed: () {
                  if (_idx < pages.length - 1) {
                    _page.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut);
                  } else {
                    _goAuth();
                  }
                },
                child: Text(_idx < pages.length - 1 ? s.t('continue_btn') : s.t('get_started')),
              ),
            ),
            const LangToggle(),
          ],
        ),
      ),
    );
  }

  void _goAuth() {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AuthScreen(app: widget.app)));
  }
}
