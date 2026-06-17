// ExpenseProvider'ın türetilmiş (derived) mantığını test eder:
// kategori toplamları, kategori/arama filtreleme ve bu ayın toplamı.
// Gerçek veritabanına dokunmaz; debugHarcamalariAyarla ile veri doğrudan
// enjekte edilir.

import 'package:flutter_test/flutter_test.dart';
import 'package:kisisel_finans_takipci/models/expense_model.dart';
import 'package:kisisel_finans_takipci/providers/expense_provider.dart';

void main() {
  group('ExpenseProvider', () {
    late ExpenseProvider provider;
    late DateTime simdi;

    setUp(() {
      provider = ExpenseProvider();
      simdi = DateTime.now();
      provider.debugHarcamalariAyarla([
        Expense(
          id: 1,
          baslik: 'Market alışverişi',
          miktar: 100.0,
          kategori: 'Market',
          tarih: DateTime(simdi.year, simdi.month, 1),
        ),
        Expense(
          id: 2,
          baslik: 'Elektrik faturası',
          miktar: 50.0,
          kategori: 'Fatura',
          tarih: DateTime(simdi.year, simdi.month, 2),
        ),
        Expense(
          id: 3,
          baslik: 'Otobüs bileti',
          miktar: 20.0,
          kategori: 'Ulaşım',
          tarih: DateTime(2020, 1, 1), // bu aydan önceki bir tarih
        ),
      ]);
    });

    test('toplamHarcama tüm harcamaların toplamıdır (filtreden bağımsız)', () {
      expect(provider.toplamHarcama, 170.0);
    });

    test('kategoriToplamlari her kategori için doğru toplamı hesaplar', () {
      final Map<String, double> toplamlar = provider.kategoriToplamlari;
      expect(toplamlar['Market'], 100.0);
      expect(toplamlar['Fatura'], 50.0);
      expect(toplamlar['Ulaşım'], 20.0);
    });

    test('kategoriSec listeyi seçilen kategoriye göre filtreler', () {
      provider.kategoriSec('Market');
      expect(provider.filtrelenmisHarcamalar.length, 1);
      expect(provider.filtrelenmisHarcamalar.first.kategori, 'Market');
    });

    test('aramaMetniDegisti başlığa göre büyük/küçük harf duyarsız filtreler',
        () {
      provider.aramaMetniDegisti('elektrik');
      expect(provider.filtrelenmisHarcamalar.length, 1);
      expect(provider.filtrelenmisHarcamalar.first.baslik, 'Elektrik faturası');
    });

    test('kategori ve arama filtresi birlikte uygulanır', () {
      provider.kategoriSec('Market');
      provider.aramaMetniDegisti('otobüs');
      expect(provider.filtrelenmisHarcamalar, isEmpty);
    });

    test('buAyToplam sadece içinde bulunulan ayın harcamalarını toplar', () {
      // Sadece id 1 ve 2 bu aya ait (id 3, 2020 tarihli)
      expect(provider.buAyToplam, 150.0);
    });
  });
}
