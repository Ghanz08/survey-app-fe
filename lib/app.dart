import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_theme.dart';
import 'config/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/survey_provider.dart';
import 'providers/user_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/surveyor/survey_create_screen.dart';
import 'screens/surveyor/survey_list_screen.dart';
import 'screens/surveyor/survey_detail_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => SurveyProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        onGenerateRoute: (settings) {
          if (settings.name == '/survey/detail') {
            final surveyId = settings.arguments as int;
            return MaterialPageRoute(
              builder: (context) => SurveyDetailScreen(surveyId: surveyId),
            );
          }
          return null;
        },
        routes: {
          '/survey/list': (context) => const SurveyListScreen(),
          '/survey/create': (context) => const SurveyCreateScreen(),
        },
      ),
    );
  }
}
