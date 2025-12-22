import 'package:flutter/material.dart';
import 'package:catering_management_app/services/auth_service.dart';
import 'package:catering_management_app/widgets/navigation_bar.dart';
import 'welcome_page.dart';
import 'apploadingpage.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, this.pageIfNotConnected});

  final Widget? pageIfNotConnected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: authService,
      builder: (context, authService, child) {
        return StreamBuilder(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return AppLoadingPage();
            } else if (snapshot.hasData) {
              return const MainNavigationBar();
            } else {
              return pageIfNotConnected ?? const WelcomePage();
            }
          },
        );
      },
    );
  }
}
