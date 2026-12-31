import 'package:bricks_company_sys/app.dart';
import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:bricks_company_sys/widgets/app_cards.dart';
import 'package:flutter/material.dart';

class LoginView extends StatelessWidget {
  const LoginView({
    super.key,
    required this.language,
    required this.users,
    required this.loginUser,
    required this.pinController,
    required this.loginError,
    required this.onUserChanged,
    required this.onSignIn,
    required this.onLanguageChanged,
    required this.text,
  });

  final Language language;
  final List<AppUser> users;
  final AppUser? loginUser;
  final TextEditingController pinController;
  final String? loginError;
  final ValueChanged<AppUser?> onUserChanged;
  final VoidCallback onSignIn;
  final ValueChanged<Language> onLanguageChanged;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E1C5), Color(0xFFD6B487)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 900;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child:
                      compact
                          ? Column(
                            children: [
                              _LoginHero(text: text, compact: true),
                              const SizedBox(height: 24),
                              _LoginCard(
                                language: language,
                                users: users,
                                loginUser: loginUser,
                                pinController: pinController,
                                loginError: loginError,
                                onUserChanged: onUserChanged,
                                onSignIn: onSignIn,
                                onLanguageChanged: onLanguageChanged,
                                text: text,
                              ),
                            ],
                          )
                          : Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 24),
                                  child: _LoginHero(text: text, compact: false),
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: _LoginCard(
                                  language: language,
                                  users: users,
                                  loginUser: loginUser,
                                  pinController: pinController,
                                  loginError: loginError,
                                  onUserChanged: onUserChanged,
                                  onSignIn: onSignIn,
                                  onLanguageChanged: onLanguageChanged,
                                  text: text,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.text, required this.compact});

  final AppText text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          text.t(
            'Brick Kiln Management System',
            'Brick Kiln Management System Urdu',
          ),
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        Text(
          text.t(
            'Windows-first operations for production, labor, loans, stock, sales, and finance.',
            'Windows-first operations Urdu',
          ),
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: compact ? WrapAlignment.center : WrapAlignment.start,
          spacing: 12,
          runSpacing: 12,
          children: [
            StatChip(label: text.t('Offline-first', 'Offline-first Urdu')),
            StatChip(label: text.t('Role-based', 'Role-based Urdu')),
            StatChip(label: text.t('Credit control', 'Credit control Urdu')),
            StatChip(label: text.t('Graphs + KPIs', 'Graphs + KPIs Urdu')),
          ],
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.language,
    required this.users,
    required this.loginUser,
    required this.pinController,
    required this.loginError,
    required this.onUserChanged,
    required this.onSignIn,
    required this.onLanguageChanged,
    required this.text,
  });

  final Language language;
  final List<AppUser> users;
  final AppUser? loginUser;
  final TextEditingController pinController;
  final String? loginError;
  final ValueChanged<AppUser?> onUserChanged;
  final VoidCallback onSignIn;
  final ValueChanged<Language> onLanguageChanged;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.t('Sign In', 'Sign In Urdu'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<AppUser>(
              isExpanded: true,
              value: loginUser,
              decoration: InputDecoration(
                labelText: text.t('User', 'User Urdu'),
                border: const OutlineInputBorder(),
              ),
              items:
                  users
                      .map(
                        (user) => DropdownMenuItem(
                          value: user,
                          child: Text(
                            user.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
              onChanged: onUserChanged,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'PIN',
                hintText: 'Use sample pins 1111-5555',
                border: const OutlineInputBorder(),
              ),
            ),
            if (loginError != null) ...[
              const SizedBox(height: 12),
              Text(
                loginError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onSignIn,
                child: Text(text.t('Open Dashboard', 'Open Dashboard Urdu')),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              text.t('Demo accounts', 'Demo accounts Urdu'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...users.map(
              (user) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${user.name} (${text.roleLabel(user.role)}) - ${user.pin}',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: SegmentedButton<Language>(
                segments: const [
                  ButtonSegment(
                    value: Language.english,
                    label: Text('English'),
                  ),
                  ButtonSegment(value: Language.urdu, label: Text('Urdu')),
                ],
                selected: {language},
                onSelectionChanged: (selection) {
                  onLanguageChanged(selection.first);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
