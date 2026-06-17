// Expense modelinin Map dönüşümlerini test eder (toMap / fromMap round-trip).

import 'package:flutter_test/flutter_test.dart';
import 'package:kisisel_finans_takipci/models/expense_model.dart';

void main() {
  group('Expense', () {
    test('toMap doğru alanları üretir', () {
      final DateTime tarih = DateTime(2026, 3, 15);
      final Expense harcama = Expense(
        id: 1,
        baslik: 'Market alışverişi',
        miktar: 250.5,
        kategori: 'Market',
        tarih: tarih,
      );

      final Map<String, dynamic> map = harcama.toMap();

      expect(map['id'], 1);
      expect(map['baslik'], 'Market alışverişi');
      expect(map['miktar'], 250.5);
      expect(map['kategori'], 'Market');
      expect(map['tarih'], tarih.toIso8601String());
    });

    test('fromMap(toMap(x)) orijinal nesneyle eşleşir', () {
      final Expense orijinal = Expense(
        id: 7,
        baslik: 'Otobüs bileti',
        miktar: 15.0,
        kategori: 'Ulaşım',
        tarih: DateTime(2026, 1, 2, 10, 30),
      );

      final Expense geriDonusturulen = Expense.fromMap(orijinal.toMap());

      expect(geriDonusturulen.id, orijinal.id);
      expect(geriDonusturulen.baslik, orijinal.baslik);
      expect(geriDonusturulen.miktar, orijinal.miktar);
      expect(geriDonusturulen.kategori, orijinal.kategori);
      expect(geriDonusturulen.tarih, orijinal.tarih);
    });

    test('copyWith yalnızca verilen alanları değiştirir', () {
      final Expense harcama = Expense(
        id: 3,
        baslik: 'Sinema',
        miktar: 100.0,
        kategori: 'Eğlence',
        tarih: DateTime(2026, 5, 1),
      );

      final Expense guncellenen = harcama.copyWith(miktar: 120.0);

      expect(guncellenen.id, harcama.id);
      expect(guncellenen.baslik, harcama.baslik);
      expect(guncellenen.miktar, 120.0);
      expect(guncellenen.kategori, harcama.kategori);
      expect(guncellenen.tarih, harcama.tarih);
    });
  });
}
