import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import '../widgets/sidebar.dart';
import 'home_screen.dart';

class MainContainerSB extends StatefulWidget {
  const MainContainerSB({super.key});

  @override
  State<MainContainerSB> createState() => _MainContainerSBState();
}

class _MainContainerSBState extends State<MainContainerSB> {
  final _drawerController = ZoomDrawerController();

  @override
  Widget build(BuildContext context) {
    return ZoomDrawer(
      controller: _drawerController,
      menuScreen: Sidebar(
        onMenuClick: (String route) {
          _drawerController.close?.call();
          // The screens already handle navigation internally or via push
          // This callback ensures the drawer closes when an item is tapped
        },
      ),
      mainScreen: const HomeScreen(),
      borderRadius: 24.0,
      showShadow: true,
      angle: 0.0,
      drawerShadowsBackgroundColor: Colors.blue[100]!,
      slideWidth: MediaQuery.of(context).size.width * 0.65,
      menuBackgroundColor: Colors.white,
    );
  }
}
