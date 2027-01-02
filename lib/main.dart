
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'auth_screen.dart';
import 'app_appearance.dart';
import 'customize_screen.dart';
import 'tournaments/tournament_screen.dart';
import 'manual_calculator_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ANUDEEPApp());
}

// ============================================================
// ANUDEEP APPLICATION
// ============================================================

class ANUDEEPApp extends StatelessWidget {
  const ANUDEEPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ANUDEEP',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090E18),
        colorSchemeSeed: const Color(0xFF22D3EE),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ============================================================
// MAIN APP SHELL
// ============================================================

class ANUDEEPMainShell extends StatefulWidget {
  const ANUDEEPMainShell({super.key});

  @override
  State<ANUDEEPMainShell> createState() =>
      _ANUDEEPMainShellState();
}

class _ANUDEEPMainShellState
    extends State<ANUDEEPMainShell> {
  late final AppAppearance appearance;

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    appearance = AppAppearance();
    appearance.load();
  }

  @override
  void dispose() {
    appearance.dispose();
    super.dispose();
  }

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void openTournamentManager() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TournamentScreen(
          appearance: appearance,
        ),
      ),
    );
  }

  void openCustomization() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomizeScreen(
          appearance: appearance,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ANUDEEPHomeScreen(
        onOpenManual: () => changeTab(1),
        onOpenAutomated: () => changeTab(2),
        onOpenTournaments: openTournamentManager,
        onOpenSettings: () => changeTab(3),
      ),

      ManualCalculatorScreen(
        appearance: appearance,
      ),

      const AutomatedScreen(),

      SettingsScreen(
        onCustomize: openCustomization,
        onOpenTournaments: openTournamentManager,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF121B2A),
        indicatorColor:
            const Color(0xFF22D3EE).withOpacity(0.18),
        selectedIndex: selectedIndex,
        onDestinationSelected: changeTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Manual',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Automated',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HOME DASHBOARD
// ============================================================

class ANUDEEPHomeScreen extends StatelessWidget {
  final VoidCallback onOpenManual;
  final VoidCallback onOpenAutomated;
  final VoidCallback onOpenTournaments;
  final VoidCallback onOpenSettings;

  const ANUDEEPHomeScreen({
    super.key,
    required this.onOpenManual,
    required this.onOpenAutomated,
    required this.onOpenTournaments,
    required this.onOpenSettings,
  });

  Widget dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = const Color(0xFF22D3EE),
  }) {
    return Card(
      color: const Color(0xFF121B2A),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 27,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090E18),
        title: const Text(
          'ANUDEEP',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF123D55),
                  Color(0xFF142238),
                  Color(0xFF121B2A),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color:
                    const Color(0xFF22D3EE).withOpacity(0.4),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sports_esports,
                  color: Color(0xFF22D3EE),
                  size: 42,
                ),
                SizedBox(height: 16),
                Text(
                  'ESPORTS MANAGEMENT',
                  style: TextStyle(
                    color: Color(0xFF22D3EE),
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Welcome to ANUDEEP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Manage tournaments, calculate match points '
                  'and organize your esports results.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'QUICK ACCESS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 12),

          dashboardCard(
            icon: Icons.emoji_events,
            title: 'Tournament Manager',
            subtitle: 'Create and manage tournaments',
            onTap: onOpenTournaments,
          ),

          const SizedBox(height: 12),

          dashboardCard(
            icon: Icons.calculate,
            title: 'Manual Calculator',
            subtitle: 'Enter team placement and kill results',
            onTap: onOpenManual,
          ),

          const SizedBox(height: 12),

          dashboardCard(
            icon: Icons.auto_awesome,
            title: 'Automated Calculator',
            subtitle:
                'Open the automated result processing area',
            onTap: onOpenAutomated,
            color: Colors.purpleAccent,
          ),

          const SizedBox(height: 12),

          dashboardCard(
            icon: Icons.palette_outlined,
            title: 'Appearance Settings',
            subtitle:
                'Customize themes, backgrounds and logo',
            onTap: onOpenSettings,
            color: Colors.orangeAccent,
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'ANUDEEP ESPORTS',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ============================================================
// AUTOMATED CALCULATOR
// ============================================================

class AutomatedScreen extends StatelessWidget {
  const AutomatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090E18),
        title: const Text(
          'AUTOMATED CALCULATOR',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 65,
                color: Colors.purpleAccent,
              ),
              const SizedBox(height: 20),
              const Text(
                'ANUDEEP AI CALCULATOR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Automated screenshot reading and AI result '
                'processing will be integrated here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.construction),
                label: const Text('Coming Soon'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SETTINGS
// ============================================================

class SettingsScreen extends StatelessWidget {
  final VoidCallback onCustomize;
  final VoidCallback onOpenTournaments;

  const SettingsScreen({
    super.key,
    required this.onCustomize,
    required this.onOpenTournaments,
  });

  Widget settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF121B2A),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: const Color(0xFF22D3EE).withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF22D3EE),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.white54,
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090E18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090E18),
        title: const Text(
          'SETTINGS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'APP CUSTOMIZATION',
            style: TextStyle(
              color: Color(0xFF22D3EE),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 14),

          settingsTile(
            icon: Icons.palette_outlined,
            title: 'Themes and Appearance',
            subtitle: 'Customize leaderboard colors and themes',
            onTap: onCustomize,
          ),

          settingsTile(
            icon: Icons.image_outlined,
            title: 'Backgrounds and Logo',
            subtitle: 'Manage your tournament backgrounds and logo',
            onTap: onCustomize,
          ),

          const SizedBox(height: 15),

          const Text(
            'TOURNAMENT MANAGEMENT',
            style: TextStyle(
              color: Color(0xFF22D3EE),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 14),

          settingsTile(
            icon: Icons.emoji_events_outlined,
            title: 'Tournament Manager',
            subtitle: 'Create and manage your tournaments',
            onTap: onOpenTournaments,
          ),

          const SizedBox(height: 30),

          const Center(
            child: Text(
              'ANUDEEP ESPORTS',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
