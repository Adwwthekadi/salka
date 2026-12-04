import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common_ui.dart';
import 'home_shell.dart';

class AuthScreen extends StatefulWidget {
  final AppState app;
  const AuthScreen({super.key, required this.app});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool emailMode = true; // vs phone
  String roleKey = 'rider';
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.route, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 10),
                  Text(s.t('app_name'),
                      style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primary)),
                ],
              ),
              const SizedBox(height: 26),
              Text(isLogin ? s.t('welcome_back') : s.t('create_account'),
                  style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMain)),
              const SizedBox(height: 4),
              Text(s.t('demo_hint'),
                  style: const TextStyle(fontSize: 14, color: AppTheme.textSub)),
              const SizedBox(height: 20),

              if (!isLogin) ...[
                _rolePicker(s),
                const SizedBox(height: 18),
                TextField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                      hintText: s.t('full_name'),
                      prefixIcon: const Icon(Icons.person_outline,
                          color: AppTheme.textSub)),
                ),
                const SizedBox(height: 12),
              ],

              // Email / phone toggle
              if (!isLogin)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.alternate_email, size: 18),
                          label: Text(s.t('email'))),
                      ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.phone, size: 18),
                          label: Text(s.t('phone'))),
                    ],
                    selected: {emailMode},
                    onSelectionChanged: (v) => setState(() => emailMode = v.first),
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: AppTheme.primary,
                      selectedForegroundColor: Colors.white,
                    ),
                  ),
                ),

              TextField(
                controller: _contact,
                keyboardType:
                    emailMode ? TextInputType.emailAddress : TextInputType.phone,
                decoration: InputDecoration(
                    hintText: emailMode ? s.t('email') : s.t('phone'),
                    prefixIcon: Icon(
                        emailMode ? Icons.mail_outline : Icons.phone_outlined,
                        color: AppTheme.textSub)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pass,
                obscureText: true,
                decoration: InputDecoration(
                    hintText: s.t('password'),
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: AppTheme.textSub)),
              ),
              const SizedBox(height: 22),

              FilledButton(
                onPressed: _submit,
                child: Text(isLogin ? s.t('login') : s.t('signup')),
              ),
              const SizedBox(height: 16),

              // divider "or"
              Row(children: [
                const Expanded(child: Divider(color: Color(0xFFD7E0EC))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(s.t('or'),
                      style: const TextStyle(color: AppTheme.textSub)),
                ),
                const Expanded(child: Divider(color: Color(0xFFD7E0EC))),
              ]),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () => _submit(),
                icon: const Icon(Icons.g_mobiledata, size: 30),
                label: Text(s.t('google_signin')),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(isLogin ? s.t('no_account') : s.t('have_account'),
                      style: const TextStyle(
                          color: AppTheme.primaryLight,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                ),
              ),
              const SizedBox(height: 6),
              const LangToggle(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rolePicker(S s) {
    Widget card(String key, IconData icon, String title, String desc) {
      final sel = roleKey == key;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => roleKey = key),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: sel ? AppTheme.primary.withOpacity(0.07) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: sel ? AppTheme.primary : const Color(0xFFD7E0EC),
                  width: sel ? 2 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: AppTheme.primary, size: 28),
                const SizedBox(height: 8),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppTheme.textMain)),
                const SizedBox(height: 2),
                Text(desc,
                    style:
                        const TextStyle(fontSize: 12.5, color: AppTheme.textSub)),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.t('role_question'),
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMain)),
        const SizedBox(height: 10),
        Row(
          children: [
            card('rider', Icons.person, s.t('rider'), s.t('rider_desc')),
            const SizedBox(width: 12),
            card('scout', Icons.hiking, s.t('scout'), s.t('scout_desc')),
          ],
        ),
      ],
    );
  }

  void _submit() {
    widget.app.login(userRoleFromKey(roleKey));
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeShell(app: widget.app)),
        (r) => false);
  }
}
