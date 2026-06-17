/// Harcama Kartı Widget'ı (Expense Card)
/// Bu widget, her bir harcama kaydını liste içinde şık bir kart olarak gösterir.
/// Swipe ile silme, düzenleme ve silme butonları içerir.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import '../utils/category_utils.dart';

class ExpenseCard extends StatelessWidget {
  /// Gösterilecek harcama nesnesi
  final Expense expense;

  /// Düzenleme butonuna basıldığında çağrılacak fonksiyon
  final VoidCallback onEdit;

  /// Silme işlemi gerçekleştiğinde çağrılacak fonksiyon
  final VoidCallback onDelete;

  /// ExpenseCard yapıcı metodu
  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Tarih formatı: gün.ay.yıl
    final String formattedDate = DateFormat('dd.MM.yyyy').format(expense.tarih);
    // Kategori rengi
    final Color categoryColor = getCategoryColor(expense.kategori);

    return Dismissible(
      // Her harcama için benzersiz anahtar
      key: Key('expense_${expense.id}'),
      // Sadece sağdan sola kaydırma ile silme
      direction: DismissDirection.endToStart,
      // Silme onayı dialog'u
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              title: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red),
                  SizedBox(width: 8.0),
                  Text('Silme Onayı'),
                ],
              ),
              content: const Text(
                'Bu harcamayı silmek istediğinize emin misiniz?',
              ),
              actions: [
                // İptal butonu
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('İptal'),
                ),
                // Sil butonu
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text('Sil'),
                ),
              ],
            );
          },
        );
      },
      // Silme onaylandığında çağrılır
      onDismissed: (direction) => onDelete(),
      // Kaydırma sırasında arka plan (kırmızı silme göstergesi)
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Sil',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
            SizedBox(width: 8.0),
            Icon(Icons.delete_outline, color: Colors.white, size: 28.0),
          ],
        ),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        elevation: 2.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.0),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Sol taraf: Kategori ikonu
                Container(
                  width: 48.0,
                  height: 48.0,
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Icon(
                    getCategoryIcon(expense.kategori),
                    color: categoryColor,
                    size: 24.0,
                  ),
                ),
                const SizedBox(width: 12.0),
                // Orta kısım: Başlık, kategori ve tarih
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Harcama başlığı
                      Text(
                        expense.baslik,
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4.0),
                      // Kategori ve tarih
                      Row(
                        children: [
                          // Kategori etiketi
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 2.0,
                            ),
                            decoration: BoxDecoration(
                              color: categoryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6.0),
                            ),
                            child: Text(
                              expense.kategori,
                              style: TextStyle(
                                color: categoryColor,
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          // Tarih
                          Icon(
                            Icons.calendar_today,
                            size: 12.0,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4.0),
                          Text(
                            formattedDate,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Sağ taraf: Tutar ve işlem butonları
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Tutar
                    Text(
                      '₺${expense.miktar.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    // İşlem butonları satırı
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Düzenleme butonu
                        InkWell(
                          onTap: onEdit,
                          borderRadius: BorderRadius.circular(8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 18.0,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4.0),
                        // Silme butonu
                        InkWell(
                          onTap: () async {
                            // Silme onayı dialog'u göster
                            final bool? confirmed = await showDialog<bool>(
                              context: context,
                              builder: (BuildContext dialogContext) {
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  title: const Row(
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.red,
                                      ),
                                      SizedBox(width: 8.0),
                                      Text('Silme Onayı'),
                                    ],
                                  ),
                                  content: const Text(
                                    'Bu harcamayı silmek istediğinize emin misiniz?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(dialogContext)
                                              .pop(false),
                                      child: const Text('İptal'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.of(dialogContext).pop(true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                      ),
                                      child: const Text('Sil'),
                                    ),
                                  ],
                                );
                              },
                            );
                            // Kullanıcı silmeyi onayladıysa
                            if (confirmed == true) {
                              onDelete();
                            }
                          },
                          borderRadius: BorderRadius.circular(8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.delete_outlined,
                              size: 18.0,
                              color: Colors.red.shade400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
