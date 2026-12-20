import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/hr_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_scaffold.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HrPulseApp());
}

class HrPulseApp extends StatelessWidget {
  const HrPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HrProvider()..init(),
      child: Consumer<HrProvider>(
        builder: (context, hr, _) {
          return MaterialApp(
            title: 'HR Pulse Dashboard',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: hr.themeMode,
            home: const ResponsiveScaffold(),
          );
        },
      ),
    );
  }
}
