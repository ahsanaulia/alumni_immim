import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'views/main_screen.dart';
import 'services/theme_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart'; // Import utama sudah cukup

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://qacbtayzjmxcvksmqbrx.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFhY2J0YXl6am14Y3Zrc21xYnJ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg5OTY3NzMsImV4cCI6MjA4NDU3Mjc3M30.KYBkBzOTNtThdUKbzzVoGEY8AME3yfXmzs1MlzPYuV8',
  
  
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Definisikan delegates agar editor tidak error Unimplemented
    const delegates = [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      FlutterQuillLocalizations.delegate, 
    ];

    const locales = [
      Locale('id', 'ID'),
      Locale('en', 'US'),
    ];

    return FutureBuilder<Map<String, dynamic>>(
      future: ThemeService().fetchActiveTheme(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: delegates,
            supportedLocales: locales,
            home: Scaffold(
              backgroundColor: Color(0xFF0A2A22),
              body: Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))),
            ),
          );
        }

        final themeData = snapshot.data!;
        final Color primary = ThemeService.fromHex(themeData['primary_color']);
        final Color secondary = ThemeService.fromHex(themeData['secondary_color']);
        final Color tertiary = ThemeService.fromHex(themeData['tertiary_color']);
        final String fontName = themeData['display_font'] ?? 'Poppins';

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'IAPIM Mobile',
          localizationsDelegates: delegates,
          supportedLocales: locales,
          theme: ThemeData(
            useMaterial3: true,
            textTheme: GoogleFonts.getTextTheme(fontName),
            primaryColor: primary,
            scaffoldBackgroundColor: secondary,
            colorScheme: ColorScheme.fromSeed(
              seedColor: primary,
              primary: primary,
              secondary: secondary,
              tertiary: tertiary,
              brightness: Brightness.light, 
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: primary,
              elevation: 0,
              centerTitle: true,
              titleTextStyle: GoogleFonts.getFont(
                fontName,
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          home: const MainScreen(),
        );
      },
    );
  }
}