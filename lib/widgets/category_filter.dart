/// Kategori Filtresi Widget'ı (Category Filter)
/// Bu widget, harcamaları kategoriye göre filtrelemek için
/// yatay kaydırılabilir FilterChip satırı gösterir.

import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../utils/category_utils.dart';

class CategoryFilter extends StatelessWidget {
  /// Şu anda seçili olan kategori (null ise "Tümü" seçili)
  final String? selectedCategory;

  /// Kategori seçildiğinde/değiştirildiğinde çağrılacak fonksiyon
  final Function(String?) onCategorySelected;

  /// CategoryFilter yapıcı metodu
  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filtre başlığı
          const Text(
            'Kategoriler',
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8.0),
          // Yatay kaydırılabilir chip listesi
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // "Tümü" chip'i - tüm harcamaları gösterir
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    avatar: Icon(
                      Icons.all_inclusive,
                      size: 18.0,
                      color: selectedCategory == null
                          ? Colors.white
                          : const Color(0xFF6A1B9A),
                    ),
                    label: const Text('Tümü'),
                    selected: selectedCategory == null,
                    onSelected: (bool selected) {
                      // Tümü seçildiğinde kategori null olarak ayarlanır
                      onCategorySelected(null);
                    },
                    selectedColor: const Color(0xFF6A1B9A),
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selectedCategory == null
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      side: BorderSide(
                        color: selectedCategory == null
                            ? const Color(0xFF6A1B9A)
                            : Colors.grey.shade300,
                      ),
                    ),
                  ),
                ),
                // Kategori chip'leri - her kategori için bir FilterChip oluşturulur
                ...Expense.kategoriler.map((String kategori) {
                  final bool isSelected = selectedCategory == kategori;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      avatar: Icon(
                        getCategoryIcon(kategori),
                        size: 18.0,
                        color:
                            isSelected ? Colors.white : const Color(0xFF6A1B9A),
                      ),
                      label: Text(kategori),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        // Seçili kategoriyi güncelle
                        onCategorySelected(selected ? kategori : null);
                      },
                      selectedColor: const Color(0xFF6A1B9A),
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF6A1B9A)
                              : Colors.grey.shade300,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
