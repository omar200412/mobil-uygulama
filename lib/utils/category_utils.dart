/// Kategori Yardımcı Fonksiyonları (Category Utils)
/// Harcama kategorilerine karşılık gelen ikon ve renkleri tek bir yerden
/// sağlayan yardımcı fonksiyonlar. Önceden expense_card.dart, category_filter.dart
/// ve add_edit_expense_screen.dart içinde ayrı ayrı tanımlıydı; burada birleştirildi.

import 'package:flutter/material.dart';

/// Kategoriye göre ikon döndürür
/// Her kategori için farklı bir Material ikonu atanmıştır
IconData getCategoryIcon(String kategori) {
  switch (kategori) {
    case 'Market':
      return Icons.shopping_cart;
    case 'Fatura':
      return Icons.receipt_long;
    case 'Kira':
      return Icons.home;
    case 'Eğlence':
      return Icons.celebration;
    case 'Ulaşım':
      return Icons.directions_car;
    case 'Sağlık':
      return Icons.local_hospital;
    case 'Diğer':
      return Icons.more_horiz;
    default:
      return Icons.category;
  }
}

/// Kategoriye göre renk döndürür
/// Her kategori için farklı bir renk tonu atanmıştır
Color getCategoryColor(String kategori) {
  switch (kategori) {
    case 'Market':
      return const Color(0xFF43A047); // Yeşil
    case 'Fatura':
      return const Color(0xFFE53935); // Kırmızı
    case 'Kira':
      return const Color(0xFF8E24AA); // Mor
    case 'Eğlence':
      return const Color(0xFFFB8C00); // Turuncu
    case 'Ulaşım':
      return const Color(0xFF1E88E5); // Mavi
    case 'Sağlık':
      return const Color(0xFFD81B60); // Pembe
    case 'Diğer':
      return const Color(0xFF757575); // Gri
    default:
      return const Color(0xFF6A1B9A); // Mor
  }
}
