/// Kişisel Finans ve Harcama Takipçisi - Ana Uygulama Dosyası
/// Bu dosya uygulamanın giriş noktasıdır.
/// MaterialApp yapılandırması ve tema ayarları burada tanımlanmıştır.
///
/// Proje: Mobil Programlama Final Projesi
/// Teknolojiler: Flutter, Dart, SQLite (sqflite)
/// Durum Yönetimi: Provider (ChangeNotifier)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/expense_provider.dart';
import 'screens/home_screen.dart';

/// Uygulamanın ana giriş noktası
void main() {
  // Flutter motor bağlamını başlat (SQLite için gerekli)
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // ExpenseProvider'ı widget ağacının en üstüne yerleştir
    // böylece tüm ekranlar context.watch/context.read ile erişebilir
    ChangeNotifierProvider(
      create: (_) => ExpenseProvider()..init(),
      child: const FinansTakipciApp(),
    ),
  );
}

/// Ana uygulama widget'ı
/// MaterialApp yapılandırmasını ve global tema ayarlarını içerir
class FinansTakipciApp extends StatelessWidget {
  /// FinansTakipciApp yapıcı metodu
  const FinansTakipciApp({super.key});

  /// Mor ana renk - hem açık hem koyu temada kullanılır
  static const Color _anaRenk = Color(0xFF6A1B9A);

  /// Ortak input/card/button tema parçalarını üreten yardımcı fonksiyon
  /// Açık ve koyu tema arasındaki farkı sadece brightness/arka plan renkleri belirler
  ThemeData _temaOlustur({required Brightness brightness}) {
    final bool koyu = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _anaRenk,
        brightness: brightness,
      ),
      scaffoldBackgroundColor:
          koyu ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      appBarTheme: AppBarTheme(
        backgroundColor: _anaRenk,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 22.0,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        elevation: 2.0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12.0)),
        ),
        color: koyu ? const Color(0xFF1E1E1E) : Colors.white,
        surfaceTintColor: koyu ? const Color(0xFF1E1E1E) : Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _anaRenk,
        foregroundColor: Colors.white,
        elevation: 4.0,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(
            color: _anaRenk,
            width: 2.0,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: koyu ? Colors.grey.shade700 : const Color(0xFFBDBDBD),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(
            color: Colors.red,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2.0,
          ),
        ),
        labelStyle: TextStyle(
            color: koyu ? Colors.grey.shade400 : const Color(0xFF757575)),
        filled: true,
        fillColor: koyu ? const Color(0xFF1E1E1E) : const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 14.0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _anaRenk,
          foregroundColor: Colors.white,
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24.0,
            vertical: 12.0,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16.0)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tema modu ExpenseProvider üzerinden yönetilir (kalıcı tercih)
    final ThemeMode themeMode = context.watch<ExpenseProvider>().themeMode;

    return MaterialApp(
      // Uygulama başlığı
      title: 'Kişisel Finans Takipçisi',

      // Debug banner'ını gizle
      debugShowCheckedModeBanner: false,

      // Açık ve koyu tema yapılandırmaları
      theme: _temaOlustur(brightness: Brightness.light),
      darkTheme: _temaOlustur(brightness: Brightness.dark),
      themeMode: themeMode,

      // Ana ekran olarak HomeScreen'i başlat
      home: const HomeScreen(),
    );
  }
}
