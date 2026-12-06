import 'package:flutter/material.dart';
import '../services/remote_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'about_screen.dart';
import 'news_screen.dart';
import 'utilities_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  AppConfig _config = AppConfig.fallback;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final cfg = await RemoteService.fetchConfig();
    if (mounted) {
      setState(() => _config = cfg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const UtilitiesScreen(),
      NewsScreen(config: _config),
      AboutScreen(config: _config),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tamil Utility Hub',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'தமிழ் பயனுள்ள கருவிகள்',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdWidget(),
          NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate_rounded),
                label: 'கருவிகள்',
              ),
              NavigationDestination(
                icon: Icon(Icons.newspaper_outlined),
                selectedIcon: Icon(Icons.newspaper_rounded),
                label: 'செய்திகள்',
              ),
              NavigationDestination(
                icon: Icon(Icons.info_outline_rounded),
                selectedIcon: Icon(Icons.info_rounded),
                label: 'தகவல்',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
