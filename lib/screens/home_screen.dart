/// Ana Ekran (Home Screen)
/// Bu ekran, uygulamanın ana sayfasıdır.
/// Toplam harcama özeti, kategori filtresi, arama ve harcama listesini gösterir.
/// Harcama ekleme, düzenleme ve silme işlemleri bu ekrandan yönetilir.
/// Veri durumu artık ExpenseProvider üzerinden yönetilir.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/expense_card.dart';
import '../widgets/animated_expense_card.dart';
import '../widgets/category_filter.dart';
import 'add_edit_expense_screen.dart';
import 'insights_screen.dart';

class HomeScreen extends StatefulWidget {
  /// HomeScreen yapıcı metodu
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Arama kutusu açık mı göstergesi
  bool _aramaAcik = false;

  /// Arama kutusu için metin kontrolcüsü
  final TextEditingController _aramaController = TextEditingController();

  /// Kullanıcıya zaten gösterilmiş son hata mesajı (tekrar tekrar göstermemek için)
  String? _sonGosterilenHata;

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  /// Belirtilen id'ye sahip harcamayı siler
  /// Silme işlemi sonrasında geri alma (undo) seçeneği sunar
  Future<void> _harcamaSil(int id) async {
    try {
      final ExpenseProvider provider = context.read<ExpenseProvider>();

      // Sil; provider geri alma için silinen harcamayı döndürür
      final Expense? silinenHarcama = await provider.harcamaSil(id);

      // Başarılı silme bildirimi göster (geri alma seçeneği ile)
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Harcama silindi'),
            backgroundColor: const Color(0xFF6A1B9A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            action: SnackBarAction(
              label: 'GERİ AL',
              textColor: Colors.white,
              onPressed: () async {
                if (silinenHarcama == null) return;
                try {
                  // Silinen harcamayı tekrar ekle (geri alma)
                  await provider.harcamaEkle(silinenHarcama);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Geri alma işlemi başarısız: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Harcama silinirken hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Harcama ekleme/düzenleme ekranına yönlendirir
  Future<void> _harcamaEkraniniAc({Expense? expense}) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditExpenseScreen(expense: expense),
      ),
    );
    // Provider zaten kaydetme sonrası kendi verisini yeniler; ekstra bir
    // şey yapmaya gerek yok.
  }

  /// Arama kutusunu açar/kapatır
  void _aramaKutusunuDegistir() {
    setState(() {
      _aramaAcik = !_aramaAcik;
      if (!_aramaAcik) {
        _aramaController.clear();
        context.read<ExpenseProvider>().aramaMetniDegisti('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider provider = context.watch<ExpenseProvider>();
    final List<Expense> harcamalar = provider.filtrelenmisHarcamalar;

    // Veri yükleme hatası oluştuysa kullanıcıya bir defaya mahsus bildir
    if (provider.hataMesaji != null &&
        provider.hataMesaji != _sonGosterilenHata) {
      _sonGosterilenHata = provider.hataMesaji;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.hataMesaji!),
              backgroundColor: Colors.red,
            ),
          );
        }
      });
    }

    return Scaffold(
      // Üst çubuk (AppBar)
      appBar: AppBar(
        title: _aramaAcik
            ? TextField(
                controller: _aramaController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Harcama ara...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) => provider.aramaMetniDegisti(value),
              )
            : const Text(
                'Finans Takipçisi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22.0,
                ),
              ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6A1B9A),
                Color(0xFF4A148C),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          // Arama aç/kapa butonu
          IconButton(
            onPressed: _aramaKutusunuDegistir,
            icon: Icon(_aramaAcik ? Icons.close : Icons.search),
            tooltip: _aramaAcik ? 'Aramayı kapat' : 'Ara',
          ),
          // İstatistikler ekranına geçiş
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InsightsScreen()),
            ),
            icon: const Icon(Icons.bar_chart),
            tooltip: 'İstatistikler',
          ),
          // Açık/koyu tema değiştirme
          IconButton(
            onPressed: () => provider.temaDegistir(),
            icon: Icon(
              provider.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: 'Temayı değiştir',
          ),
        ],
      ),
      // Ana içerik
      body: provider.yukleniyor
          ? const Center(
              // Yükleniyor göstergesi
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Color(0xFF6A1B9A),
                  ),
                  SizedBox(height: 16.0),
                  Text(
                    'Veriler yükleniyor...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16.0,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // 1. Toplam harcama özet kartı (aktif filtreye göre)
                SummaryCard(
                  toplamHarcama: provider.toplamHarcama,
                  kategoriToplamlari: provider.kategoriToplamlari,
                ),
                // 2. Kategori filtresi
                CategoryFilter(
                  selectedCategory: provider.seciliKategori,
                  onCategorySelected: (String? kategori) {
                    provider.kategoriSec(kategori);
                  },
                ),
                const SizedBox(height: 8.0),
                // 3. Harcama listesi veya boş durum gösterimi
                Expanded(
                  child: harcamalar.isEmpty
                      ? Center(
                          // Harcama yoksa boş durum gösterimi.
                          // SingleChildScrollView: SummaryCard + bütçe bölümü
                          // küçük ekranlarda fazla yer kaplarsa burası taşma
                          // yapmadan kayabilir.
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: 80.0,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16.0),
                                Text(
                                  'Henüz harcama eklenmedi',
                                  style: TextStyle(
                                    fontSize: 18.0,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8.0),
                                Text(
                                  'Yeni bir harcama eklemek için\n+ butonuna dokunun',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          // Harcama listesi
                          padding: const EdgeInsets.only(bottom: 80.0),
                          itemCount: harcamalar.length,
                          itemBuilder: (context, index) {
                            final Expense harcama = harcamalar[index];
                            // ValueKey ile her kart kendi kimliğini korur;
                            // böylece AnimatedExpenseCard sadece gerçekten
                            // yeni eklenen kartlarda animasyon oynatır.
                            return AnimatedExpenseCard(
                              key: ValueKey('expense_anim_${harcama.id}'),
                              child: ExpenseCard(
                                expense: harcama,
                                // Düzenleme butonuna basıldığında
                                onEdit: () =>
                                    _harcamaEkraniniAc(expense: harcama),
                                // Silme işlemi
                                onDelete: () {
                                  if (harcama.id != null) {
                                    _harcamaSil(harcama.id!);
                                  }
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      // Yeni harcama ekleme butonu (FAB)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _harcamaEkraniniAc(),
        backgroundColor: const Color(0xFF6A1B9A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Harcama Ekle',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 4.0,
      ),
    );
  }
}
