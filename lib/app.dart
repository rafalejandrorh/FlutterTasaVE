import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/rate_repository.dart';
import 'presentation/providers/calculator_provider.dart';
import 'presentation/providers/rates_provider.dart';
import 'presentation/screens/home_screen.dart';

class TasaApp extends StatelessWidget {
  const TasaApp({super.key, required this.repository});

  final RateRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<RateRepository>.value(value: repository),
        ChangeNotifierProvider(create: (context) => RatesProvider(repository: context.read<RateRepository>())),
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        theme: AppTheme.light(),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es', 'VE'), Locale('en')],
        home: const HomeScreen(),
      ),
    );
  }
}
