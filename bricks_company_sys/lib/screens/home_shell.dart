import 'package:bricks_company_sys/app.dart';
import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/models/enums.dart';
import 'package:bricks_company_sys/screens/attendance_screen.dart';
import 'package:bricks_company_sys/screens/finance_screen.dart';
import 'package:bricks_company_sys/screens/inventory_screen.dart';
import 'package:bricks_company_sys/screens/login_view.dart';
import 'package:bricks_company_sys/screens/modules.dart'
    hide
        buildAttendanceModule,
        buildFinanceModule,
        buildInventoryModule,
        buildPayrollModule,
        buildProductionModule,
        buildReportsModule,
        buildSalesModule;
import 'package:bricks_company_sys/screens/payroll_screen.dart';
import 'package:bricks_company_sys/screens/production_screen.dart';
import 'package:bricks_company_sys/screens/reports_screen.dart';
import 'package:bricks_company_sys/screens/sales_screen.dart';
import 'package:bricks_company_sys/screens/worker_screen.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  final Language language;
  final ValueChanged<Language> onLanguageChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final AppState state = AppState();
  final TextEditingController pinController = TextEditingController();

  AppUser? loginUser;
  AppUser? activeUser;
  Module selectedModule = Module.dashboard;
  String? loginError;

  AppText get text => AppText(widget.language);

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (activeUser == null) {
      return LoginView(
        language: widget.language,
        users: state.users,
        loginUser: loginUser,
        pinController: pinController,
        loginError: loginError,
        onUserChanged: (value) {
          setState(() {
            loginUser = value;
            loginError = null;
          });
        },
        onSignIn: signIn,
        onLanguageChanged: widget.onLanguageChanged,
        text: text,
      );
    }

    final user = activeUser!;
    final availableModules = state.modulesForRole(user.role);
    if (!availableModules.contains(selectedModule)) {
      selectedModule = availableModules.first;
    }

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 94,
            color: const Color(0xFF4B2E1F),
            child: Column(
              children: [
                const SizedBox(height: 18),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFD9B58E),
                  child: Text(
                    user.name.characters.first,
                    style: const TextStyle(
                      color: Color(0xFF4B2E1F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    user.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: NavigationRail(
                    backgroundColor: const Color(0xFF4B2E1F),
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: availableModules.indexOf(selectedModule),
                    selectedIconTheme: const IconThemeData(
                      color: Color(0xFFD9B58E),
                    ),
                    selectedLabelTextStyle: const TextStyle(
                      color: Color(0xFFD9B58E),
                    ),
                    unselectedIconTheme: const IconThemeData(
                      color: Colors.white70,
                    ),
                    unselectedLabelTextStyle: const TextStyle(
                      color: Colors.white70,
                    ),
                    onDestinationSelected: (index) {
                      setState(() {
                        selectedModule = availableModules[index];
                      });
                    },
                    destinations:
                        availableModules
                            .map(
                              (module) => NavigationRailDestination(
                                icon: Icon(text.moduleIcon(module)),
                                label: Text(text.moduleLabel(module)),
                              ),
                            )
                            .toList(),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      activeUser = null;
                      loginUser = null;
                      pinController.clear();
                      loginError = null;
                    });
                  },
                  icon: const Icon(Icons.logout, color: Colors.white),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  buildTopBar(user),
                  const SizedBox(height: 20),
                  Expanded(child: buildModuleView(selectedModule)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTopBar(AppUser user) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.moduleLabel(selectedModule),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text('Signed in as ${user.name} • ${text.roleLabel(user.role)}'),
            ],
          ),
        ),
        FilledButton.tonalIcon(
          onPressed: () {
            final next =
                widget.language == Language.english
                    ? Language.urdu
                    : Language.english;
            widget.onLanguageChanged(next);
          },
          icon: const Icon(Icons.translate),
          label: Text(widget.language == Language.english ? 'Urdu' : 'English'),
        ),
      ],
    );
  }

  Widget buildModuleView(Module module) {
    state.ensureSystemInventoryItems();
    switch (module) {
      case Module.dashboard:
        return buildDashboard(context: context, state: state, text: text);
      case Module.workers:
        return buildWorkersModule(
          context: context,
          state: state,
          text: text,
          refresh: refresh,
        );
      case Module.inventory:
        return buildInventoryModule(
          context: context,
          state: state,
          text: text,
          refresh: refresh,
        );
      case Module.production:
        return buildProductionModule(
          context: context,
          state: state,
          text: text,
          refresh: refresh,
        );
      case Module.attendance:
        return buildAttendanceModule(
          context: context,
          state: state,
          text: text,
          refresh: refresh,
        );
      case Module.payroll:
        return buildPayrollModule(
          context: context,
          state: state,
          text: text,
          refresh: refresh,
        );
      case Module.sales:
        return buildSalesModule(
          context: context,
          state: state,
          text: text,
          refresh: refresh,
        );
      case Module.finance:
        return buildFinanceModule(context: context, state: state, text: text);
      case Module.reports:
        return buildReportsModule(context: context, state: state, text: text);
    }
  }

  void signIn() {
    final user = loginUser;
    if (user == null) {
      setState(() {
        loginError = 'Please choose a user.';
      });
      return;
    }
    if (pinController.text != user.pin) {
      setState(() {
        loginError = 'Invalid PIN.';
      });
      return;
    }
    setState(() {
      loginError = null;
      activeUser = user;
      selectedModule = state.modulesForRole(user.role).first;
    });
  }

  void refresh() {
    setState(() {});
  }
}
