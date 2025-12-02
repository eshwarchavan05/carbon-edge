import 'package:carbonedge/splash_screen.dart';
import 'package:carbonedge/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'package:carbonedge/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CarbonEdgeApp());
}

class CarbonEdgeApp extends StatelessWidget {
  const CarbonEdgeApp({super.key}); 

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CarbonEdge',
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
