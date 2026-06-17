// Bu dosya, uygulama için gerçek bir smoke test içerir.
// (Önceden Flutter'ın varsayılan "counter" şablon testiydi; bu uygulamayla
// hiçbir ilgisi yoktu, gerçek bir testle değiştirildi.)
//
// Gerçek SQLite veritabanına dokunmamak için ExpenseProvider, init() çağrılmadan
// debugHarcamalariAyarla ile boş bir listeyle elle hazırlanır ve widget ağacına
// ChangeNotifierProvider.value ile enjekte edilir.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kisisel_finans_takipci/main.dart';
import 'package:kisisel_finans_takipci/providers/expense_provider.dart';

void main() {
  testWidgets('Harcama yokken boş durum mesajı gösterilir', (tester) async {
    final ExpenseProvider provider = ExpenseProvider();
    // Gerçek veritabanına gitmeden boş bir liste ile durumu hazırla.
    provider.debugHarcamalariAyarla([]);

    await tester.pumpWidget(
      ChangeNotifierProvider<ExpenseProvider>.value(
        value: provider,
        child: const FinansTakipciApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Henüz harcama eklenmedi'), findsOneWidget);
    expect(find.text('Finans Takipçisi'), findsOneWidget);
    // Harcama ekle butonu görünür olmalı
    expect(find.text('Harcama Ekle'), findsOneWidget);
  });
}
