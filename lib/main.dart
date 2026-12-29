import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import 'features/meetups/data/mobilelab.dart';
import 'features/meetups/presentation/store.dart';
import 'features/meetups/presentation/ui.dart';
import 'features/meetups/presentation/home.dart';

void main() {
  const configured = String.fromEnvironment('MOBILELAB_URL');
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final origin = configured.isNotEmpty
      ? configured
      : android
      ? 'http://10.0.2.2:4566'
      : 'http://127.0.0.1:4566';
  runApp(RondaPar(Workshop(LabRepository(http.Client(), origin))));
}

class RondaPar extends StatelessWidget {
  const RondaPar(this.store, {super.key});
  final Workshop store;
  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ronda Par',
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal)
            .copyWith(primary: teal, surface: paper, onSurface: ink),
        scaffoldBackgroundColor: paper,
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          scrolledUnderElevation: 0,
          foregroundColor: ink,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: shape,
            minimumSize: const Size(48, 54),
            textStyle: face(16).copyWith(fontFamily: 'Roboto'),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: shape,
            minimumSize: const Size(48, 52),
            side: const BorderSide(color: teal),
            textStyle: face(16).copyWith(fontFamily: 'Roboto'),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: muted),
          ),
        ),
      ),
      home: Home(store),
    );
  }
}
