import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/view/pages/main_screen.dart';
import 'package:toastification/toastification.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      config: ToastificationConfig(
        alignment: Alignment.topCenter,
        itemWidth: 420,
        maxToastLimit: 1,
        maxTitleLines: 2,
        maxDescriptionLines: 4,
        marginBuilder: (context, alignment) =>
            const EdgeInsets.only(top: 8),
      ),
      child: MaterialApp(
        title: 'GPA Calculator',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const MainScreen(),
      ),
    );
  }
}
