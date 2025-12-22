import 'package:flutter/material.dart';
import 'package:catering_management_app/services/auth_service.dart';
import 'package:catering_management_app/screens/home_dashboard.dart';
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
            print(
              'Auth state: ${snapshot.connectionState}, Has data: ${snapshot.hasData}, User: ${snapshot.data}',
            );
            Widget widget;
            if (snapshot.connectionState == ConnectionState.waiting) {
              widget = AppLoadingPage();
            } else if (snapshot.hasData) {
              return const HomeDashboard();
            } else {
              widget = pageIfNotConnected ?? const WelcomePage();
            }
            return widget;
          },
        );
      },
    );
  }
}
