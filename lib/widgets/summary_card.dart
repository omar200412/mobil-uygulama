/// Özet Kartı Widget'ı (Summary Card)
/// Bu widget, ana ekranda toplam harcama miktarını, kategori bazlı harcama
/// dağılımını ve içinde bulunulan ayın bütçe durumunu şık bir gradient
/// kart içinde gösterir.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class SummaryCard extends StatelessWidget {
  /// Toplam harcama miktarı (TL) - aktif filtreye göre
  final double toplamHarcama;

  /// Kategori bazlı harcama toplamları (kategori: toplam) - aktif filtreye göre
  final Map<String, double> kategoriToplamlari;

  /// SummaryCard yapıcı metodu
  const SummaryCard({
    super.key,
    required this.toplamHarcama,
    required this.kategoriToplamlari,
  });

  /// Bütçeyi düzenleme dialog'unu açar
  Future<void> _butceDuzenle(BuildContext context) async {
    final ExpenseProvider provider = context.read<ExpenseProvider>();
    final TextEditingController controller = TextEditingController(
      text:
          provider.aylikButce > 0 ? provider.aylikButce.toStringAsFixed(0) : '',
    );

    final double? yeniButce = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          title: const Text('Aylık Bütçe'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Bütçe tutarı (₺)',
              prefixIcon: Icon(Icons.savings_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                final double? deger =
                    double.tryParse(controller.text.replaceAll(',', '.'));
                Navigator.of(dialogContext).pop(deger ?? 0.0);
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );

    if (yeniButce != null) {
      await provider.butceGuncelle(yeniButce);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider provider = context.watch<ExpenseProvider>();
    final double butce = provider.aylikButce;
    final double buAyToplam = provider.buAyToplam;
    final double oran = butce > 0 ? (buAyToplam / butce).clamp(0.0, 1.5) : 0.0;

    // Bütçe oranına göre durum rengi
    final Color durumRengi = oran >= 1.0
        ? Colors.redAccent
        : oran >= 0.7
            ? Colors.orangeAccent
            : Colors.lightGreenAccent;

    return Container(
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        // Mor-indigo gradient arkaplan
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6A1B9A), // Koyu mor
            Color(0xFF4A148C), // Daha koyu mor
            Color(0xFF283593), // İndigo
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.0),
        // Gölge efekti
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1B9A).withOpacity(0.4),
            blurRadius: 15.0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst kısım: ikon ve başlık
            Row(
              children: [
                // Cüzdan ikonu
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 28.0,
                  ),
                ),
                const SizedBox(width: 12.0),
                // Başlık metni
                const Text(
                  'Toplam Harcama',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            // Toplam tutar
            Text(
              '₺${toplamHarcama.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36.0,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16.0),
            // Ayırıcı çizgi
            Container(
              height: 1.0,
              color: Colors.white.withOpacity(0.2),
            ),
            const SizedBox(height: 12.0),
            // Kategori dağılımı başlığı
            const Text(
              'Kategori Dağılımı',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13.0,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8.0),
            // Kategori chip'leri - yatay kaydırılabilir
            SizedBox(
              height: 32.0,
              child: kategoriToplamlari.isEmpty
                  ? const Text(
                      'Henüz veri yok',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12.0,
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kategoriToplamlari.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8.0),
                      itemBuilder: (context, index) {
                        final String kategori =
                            kategoriToplamlari.keys.elementAt(index);
                        final double toplam =
                            kategoriToplamlari.values.elementAt(index);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Text(
                            '$kategori: ₺${toplam.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.0,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16.0),
            Container(
              height: 1.0,
              color: Colors.white.withOpacity(0.2),
            ),
            const SizedBox(height: 12.0),
            // Aylık bütçe bölümü
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Bu Ayın Bütçesi',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _butceDuzenle(context),
                  borderRadius: BorderRadius.circular(8.0),
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(Icons.edit, color: Colors.white70, size: 16.0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            if (butce <= 0)
              GestureDetector(
                onTap: () => _butceDuzenle(context),
                child: const Text(
                  'Bütçe belirlemek için dokunun',
                  style: TextStyle(color: Colors.white54, fontSize: 12.0),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: LinearProgressIndicator(
                      value: oran.clamp(0.0, 1.0),
                      minHeight: 8.0,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(durumRengi),
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    oran >= 1.0
                        ? 'Bütçeyi ₺${(buAyToplam - butce).toStringAsFixed(2)} aştınız'
                        : '₺${buAyToplam.toStringAsFixed(2)} / ₺${butce.toStringAsFixed(2)} • ₺${(butce - buAyToplam).toStringAsFixed(2)} kaldı',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12.0),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
