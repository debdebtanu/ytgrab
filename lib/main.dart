// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0A0A0F),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const YTGrabApp());
}

class YTGrabApp extends StatelessWidget {
  const YTGrabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YTGrab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF3D3D),
          secondary: Color(0xFFFF7043),
          surface: Color(0xFF13131A),
          background: Color(0xFF0A0A0F),
          onPrimary: Colors.white,
          onSurface: Color(0xFFF0F0F5),
        ),
        textTheme: GoogleFonts.dmMonoTextTheme(ThemeData.dark().textTheme).copyWith(
          displayLarge: GoogleFonts.syne(
            fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFFF0F0F5),
          ),
          displayMedium: GoogleFonts.syne(
            fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFFF0F0F5),
          ),
          titleLarge: GoogleFonts.syne(
            fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFF0F0F5),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF13131A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2A2A3A)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2A2A3A)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFFF3D3D), width: 1.5),
          ),
          hintStyle: GoogleFonts.dmMono(color: const Color(0xFF6B6B85), fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF3D3D),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w700),
            elevation: 0,
          ),
        ),
        cardTheme: CardTheme(
          color: const Color(0xFF13131A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF2A2A3A)),
          ),
          elevation: 0,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        }),
      ),
      home: const HomeScreen(),
    );
  }
}
