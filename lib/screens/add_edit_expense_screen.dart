/// Harcama Ekleme/Düzenleme Ekranı (Add/Edit Expense Screen)
/// Bu ekran, yeni bir harcama eklemek veya mevcut bir harcamayı düzenlemek için kullanılır.
/// Form doğrulama (validation) ve hata kontrolleri içerir.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../utils/category_utils.dart';

class AddEditExpenseScreen extends StatefulWidget {
  /// Düzenlenecek harcama nesnesi (null ise yeni harcama ekleme modu)
  final Expense? expense;

  /// AddEditExpenseScreen yapıcı metodu
  /// [expense] parametresi verilirse düzenleme modu, verilmezse ekleme modu aktif olur
  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  /// Form anahtarı - form doğrulama işlemleri için kullanılır
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// Başlık girişi için metin kontrolcüsü
  late TextEditingController _baslikController;

  /// Tutar girişi için metin kontrolcüsü
  late TextEditingController _miktarController;

  /// Seçili kategori (varsayılan: Market)
  String _seciliKategori = 'Market';

  /// Seçili tarih (varsayılan: bugün)
  DateTime _seciliTarih = DateTime.now();

  /// Kaydetme işlemi devam ediyor mu göstergesi
  bool _kaydediliyor = false;

  /// Düzenleme modu mu kontrol eden getter
  bool get _duzenleModu => widget.expense != null;

  @override
  void initState() {
    super.initState();
    // Metin kontrolcülerini başlat
    _baslikController = TextEditingController();
    _miktarController = TextEditingController();

    // Eğer düzenleme modundaysa, mevcut harcama verilerini forma yükle
    if (_duzenleModu) {
      _baslikController.text = widget.expense!.baslik;
      _miktarController.text = widget.expense!.miktar.toStringAsFixed(2);
      _seciliKategori = widget.expense!.kategori;
      _seciliTarih = widget.expense!.tarih;
    }
  }

  @override
  void dispose() {
    // Metin kontrolcülerini temizle (bellek sızıntısını önle)
    _baslikController.dispose();
    _miktarController.dispose();
    super.dispose();
  }

  /// Tarih seçici dialog'unu gösterir
  /// Kullanıcının harcama tarihini seçmesini sağlar
  Future<void> _tarihSec() async {
    final DateTime? secilenTarih = await showDatePicker(
      context: context,
      initialDate: _seciliTarih,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('tr', 'TR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6A1B9A),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    // Kullanıcı bir tarih seçtiyse state'i güncelle
    if (secilenTarih != null) {
      setState(() {
        _seciliTarih = secilenTarih;
      });
    }
  }

  /// Form verilerini doğrular ve harcamayı veritabanına kaydeder
  /// Ekleme veya güncelleme moduna göre uygun işlemi gerçekleştirir
  Future<void> _kaydet() async {
    // Form doğrulaması başarısızsa işlemi durdur
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _kaydediliyor = true;
    });

    try {
      // Tutar değerini parse et (virgülü noktaya çevir)
      final String miktarText = _miktarController.text.replaceAll(',', '.');
      final double miktar = double.parse(miktarText);

      // Expense nesnesi oluştur
      final Expense harcama = Expense(
        id: _duzenleModu ? widget.expense!.id : null,
        baslik: _baslikController.text.trim(),
        miktar: miktar,
        kategori: _seciliKategori,
        tarih: _seciliTarih,
      );

      // Ekleme veya güncelleme moduna göre provider üzerinden işlem yap
      final ExpenseProvider provider = context.read<ExpenseProvider>();
      if (_duzenleModu) {
        // Mevcut harcamayı güncelle
        await provider.harcamaGuncelle(harcama);
      } else {
        // Yeni harcama ekle
        await provider.harcamaEkle(harcama);
      }

      // İşlem başarılıysa önceki ekrana dön ve başarı durumunu bildir
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      // Kaydetme hatası durumunda kullanıcıya hata mesajı göster
      setState(() {
        _kaydediliyor = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Harcama kaydedilirken hata oluştu: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tarih formatı: gün.ay.yıl
    final String formattedDate = DateFormat('dd.MM.yyyy').format(_seciliTarih);

    return Scaffold(
      // Üst çubuk (AppBar)
      appBar: AppBar(
        title: Text(
          _duzenleModu ? 'Harcama Düzenle' : 'Harcama Ekle',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20.0,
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
        // Kaydet butonu
        actions: [
          _kaydediliyor
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 24.0,
                    height: 24.0,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.0,
                    ),
                  ),
                )
              : IconButton(
                  onPressed: _kaydet,
                  icon: const Icon(Icons.check, size: 28.0),
                  tooltip: 'Kaydet',
                ),
        ],
      ),
      // Form içeriği
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Başlık bilgi kartı
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF6A1B9A).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: const Color(0xFF6A1B9A).withOpacity(0.1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _duzenleModu ? Icons.edit_note : Icons.add_card,
                      color: const Color(0xFF6A1B9A),
                      size: 28.0,
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Text(
                        _duzenleModu
                            ? 'Harcama bilgilerini güncelleyin'
                            : 'Yeni harcama bilgilerini girin',
                        style: const TextStyle(
                          color: Color(0xFF6A1B9A),
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              // 1. Başlık giriş alanı
              TextFormField(
                controller: _baslikController,
                decoration: InputDecoration(
                  labelText: 'Başlık',
                  hintText: 'Harcama başlığını girin',
                  prefixIcon: const Icon(
                    Icons.title,
                    color: Color(0xFF6A1B9A),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF6A1B9A),
                      width: 2.0,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                textCapitalization: TextCapitalization.sentences,
                // Başlık doğrulama kuralları
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Başlık boş bırakılamaz';
                  }
                  if (value.trim().length < 2) {
                    return 'Başlık en az 2 karakter olmalıdır';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),

              // 2. Tutar giriş alanı
              TextFormField(
                controller: _miktarController,
                decoration: InputDecoration(
                  labelText: 'Tutar (₺)',
                  hintText: 'Harcama tutarını girin',
                  prefixIcon: const Icon(
                    Icons.attach_money,
                    color: Color(0xFF6A1B9A),
                  ),
                  suffixText: '₺',
                  suffixStyle: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6A1B9A),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF6A1B9A),
                      width: 2.0,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                // Tutar doğrulama kuralları
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tutar boş bırakılamaz';
                  }
                  // Virgülü noktaya çevirerek kontrol et
                  final String temizDeger = value.replaceAll(',', '.');
                  final double? miktar = double.tryParse(temizDeger);
                  if (miktar == null) {
                    return 'Geçerli bir sayı girin (örn: 150.50)';
                  }
                  if (miktar <= 0) {
                    return 'Tutar 0\'dan büyük olmalıdır';
                  }
                  if (miktar > 1000000) {
                    return 'Tutar 1.000.000 TL\'den küçük olmalıdır';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),

              // 3. Kategori seçim alanı (Dropdown)
              DropdownButtonFormField<String>(
                value: _seciliKategori,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(
                    getCategoryIcon(_seciliKategori),
                    color: const Color(0xFF6A1B9A),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF6A1B9A),
                      width: 2.0,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                // Kategori listesinden seçenekler oluştur
                items: Expense.kategoriler.map((String kategori) {
                  return DropdownMenuItem<String>(
                    value: kategori,
                    child: Row(
                      children: [
                        Icon(
                          getCategoryIcon(kategori),
                          size: 20.0,
                          color: const Color(0xFF6A1B9A),
                        ),
                        const SizedBox(width: 8.0),
                        Text(kategori),
                      ],
                    ),
                  );
                }).toList(),
                // Kategori değiştiğinde state'i güncelle
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _seciliKategori = newValue;
                    });
                  }
                },
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen bir kategori seçin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),

              // 4. Tarih seçim alanı
              InkWell(
                onTap: _tarihSec,
                borderRadius: BorderRadius.circular(12.0),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tarih',
                    prefixIcon: const Icon(
                      Icons.calendar_today,
                      color: Color(0xFF6A1B9A),
                    ),
                    suffixIcon: const Icon(
                      Icons.arrow_drop_down,
                      color: Color(0xFF6A1B9A),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  child: Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 16.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32.0),

              // Kaydet butonu
              SizedBox(
                height: 54.0,
                child: ElevatedButton(
                  onPressed: _kaydediliyor ? null : _kaydet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1B9A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    elevation: 3.0,
                  ),
                  child: _kaydediliyor
                      ? const SizedBox(
                          width: 24.0,
                          height: 24.0,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.0,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _duzenleModu ? Icons.update : Icons.save,
                              size: 22.0,
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              _duzenleModu
                                  ? 'Harcamayı Güncelle'
                                  : 'Harcamayı Kaydet',
                              style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
