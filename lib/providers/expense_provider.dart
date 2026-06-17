/// Harcama Sağlayıcısı (Expense Provider)
/// Uygulamanın tüm harcama verisi durumunu (state) yöneten ChangeNotifier sınıfı.
/// Ekranlar artık veritabanına doğrudan değil, bu sınıf üzerinden erişir.
/// Kategori/arama filtrelerini, aylık bütçeyi ve tema modunu da burada yönetilir.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';
import '../services/database_helper.dart';

class ExpenseProvider extends ChangeNotifier {
  /// Veritabanı yardımcı sınıfı referansı
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  /// SharedPreferences anahtarları
  static const String _butcePrefKey = 'aylik_butce';
  static const String _temaPrefKey = 'tema_modu';

  /// Tüm harcamalar (filtre uygulanmamış, veritabanından gelen ham liste)
  List<Expense> _harcamalar = [];

  /// Şu anda seçili kategori filtresi (null = tüm kategoriler)
  String? _seciliKategori;

  /// Arama kutusuna girilen metin
  String _aramaMetni = '';

  /// Veri yükleniyor mu göstergesi
  bool _yukleniyor = true;

  /// Son oluşan hata mesajı (varsa)
  String? _hataMesaji;

  /// Aylık bütçe limiti (0 = belirlenmemiş)
  double _aylikButce = 0.0;

  /// Uygulama tema modu (varsayılan: sistem)
  ThemeMode _themeMode = ThemeMode.light;

  // ==================== GETTER'LAR ====================

  String? get seciliKategori => _seciliKategori;
  String get aramaMetni => _aramaMetni;
  bool get yukleniyor => _yukleniyor;
  String? get hataMesaji => _hataMesaji;
  double get aylikButce => _aylikButce;
  ThemeMode get themeMode => _themeMode;

  /// Kategori ve arama metnine göre filtrelenmiş harcama listesi
  List<Expense> get filtrelenmisHarcamalar {
    return _harcamalar.where((harcama) {
      final bool kategoriUyumlu =
          _seciliKategori == null || harcama.kategori == _seciliKategori;
      final bool aramaUyumlu = _aramaMetni.trim().isEmpty ||
          harcama.baslik
              .toLowerCase()
              .contains(_aramaMetni.trim().toLowerCase());
      return kategoriUyumlu && aramaUyumlu;
    }).toList();
  }

  /// Tüm harcamaların toplamı (kategori/arama filtresinden bağımsız)
  /// Özet kartında her zaman genel toplamı göstermek için kullanılır
  double get toplamHarcama =>
      _harcamalar.fold(0.0, (toplam, h) => toplam + h.miktar);

  /// Tüm harcamalara göre kategori bazlı toplamlar (filtreden bağımsız)
  Map<String, double> get kategoriToplamlari {
    final Map<String, double> toplamlar = {};
    for (final harcama in _harcamalar) {
      toplamlar[harcama.kategori] =
          (toplamlar[harcama.kategori] ?? 0.0) + harcama.miktar;
    }
    return toplamlar;
  }

  /// İçinde bulunulan ayın toplam harcaması (bütçe karşılaştırması için,
  /// kategori/arama filtresinden bağımsız olarak tüm harcamalar üzerinden hesaplanır)
  double get buAyToplam {
    final DateTime simdi = DateTime.now();
    return _harcamalar
        .where(
            (h) => h.tarih.year == simdi.year && h.tarih.month == simdi.month)
        .fold(0.0, (toplam, h) => toplam + h.miktar);
  }

  // ==================== BAŞLATMA ====================

  /// Provider oluşturulduğunda çağrılır: tercihleri yükler ve harcamaları getirir
  Future<void> init() async {
    await _tercihleriYukle();
    await verileriYukle();
  }

  /// SharedPreferences'tan bütçe ve tema tercihlerini yükler
  Future<void> _tercihleriYukle() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _aylikButce = prefs.getDouble(_butcePrefKey) ?? 0.0;
    final String? temaDegeri = prefs.getString(_temaPrefKey);
    _themeMode = temaDegeri == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  // ==================== VERİ İŞLEMLERİ ====================

  /// Veritabanından tüm harcamaları yeniden yükler
  Future<void> verileriYukle() async {
    try {
      _yukleniyor = true;
      _hataMesaji = null;
      notifyListeners();

      _harcamalar = await _databaseHelper.tumHarcamalariGetir();

      _yukleniyor = false;
      notifyListeners();
    } catch (e) {
      _yukleniyor = false;
      _hataMesaji = 'Veriler yüklenirken hata oluştu: $e';
      notifyListeners();
    }
  }

  /// Yeni bir harcama ekler ve listeyi yeniler
  Future<void> harcamaEkle(Expense harcama) async {
    await _databaseHelper.harcamaEkle(harcama);
    await verileriYukle();
  }

  /// Mevcut bir harcamayı günceller ve listeyi yeniler
  Future<void> harcamaGuncelle(Expense harcama) async {
    await _databaseHelper.harcamaGuncelle(harcama);
    await verileriYukle();
  }

  /// Belirtilen id'ye sahip harcamayı siler ve listeyi yeniler
  /// Silinen harcamayı geri alma (undo) işlemleri için döndürür
  Future<Expense?> harcamaSil(int id) async {
    Expense? silinenHarcama;
    for (final harcama in _harcamalar) {
      if (harcama.id == id) {
        silinenHarcama = harcama;
        break;
      }
    }
    await _databaseHelper.harcamaSil(id);
    await verileriYukle();
    return silinenHarcama;
  }

  /// Son 6 ayın aylık toplamlarını getirir (insights ekranı için)
  Future<List<Map<String, dynamic>>> sonAltiAyToplamlariniGetir() {
    return _databaseHelper.sonAltiAyToplamlariniGetir();
  }

  /// Testler için: gerçek veritabanına dokunmadan harcama listesini
  /// doğrudan ayarlar. Sadece türetilmiş (derived) getter'ların mantığını
  /// test etmek için kullanılır, üretim kodunda çağrılmamalıdır.
  @visibleForTesting
  void debugHarcamalariAyarla(List<Expense> harcamalar) {
    _harcamalar = harcamalar;
    _yukleniyor = false;
    notifyListeners();
  }

  // ==================== FİLTRE İŞLEMLERİ ====================

  /// Kategori filtresini değiştirir
  void kategoriSec(String? kategori) {
    _seciliKategori = kategori;
    notifyListeners();
  }

  /// Arama metnini günceller
  void aramaMetniDegisti(String metin) {
    _aramaMetni = metin;
    notifyListeners();
  }

  // ==================== BÜTÇE İŞLEMLERİ ====================

  /// Aylık bütçe limitini günceller ve cihazda kalıcı olarak saklar
  Future<void> butceGuncelle(double yeniButce) async {
    _aylikButce = yeniButce;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_butcePrefKey, yeniButce);
  }

  // ==================== TEMA İŞLEMLERİ ====================

  /// Açık/koyu temayı değiştirir ve cihazda kalıcı olarak saklar
  Future<void> temaDegistir() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _temaPrefKey, _themeMode == ThemeMode.dark ? 'dark' : 'light');
  }
}
