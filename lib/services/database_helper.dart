/// Veritabanı Yardımcı Sınıfı (Database Helper)
/// Bu dosya, SQLite veritabanı işlemlerini yöneten singleton sınıfı içerir.
/// Tüm CRUD (Oluşturma, Okuma, Güncelleme, Silme) işlemleri burada tanımlanmıştır.
///
/// Web platformunda: Bellek içi (in-memory) depolama kullanılır.
/// Mobil/Masaüstü platformlarında: SQLite veritabanı kullanılır.

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense_model.dart';

class DatabaseHelper {
  /// Singleton örneği - uygulama genelinde tek bir DatabaseHelper nesnesi kullanılır
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  /// Veritabanı referansı (lazy initialization ile yüklenir) - sadece native platformlarda
  static Database? _database;

  /// Web platformu için bellek içi harcama listesi
  static final List<Map<String, dynamic>> _webStorage = [];

  /// Web platformu için otomatik artan id sayacı
  static int _webIdCounter = 0;

  /// Veritabanı dosyasının adı
  static const String _databaseName = 'finans_takipci.db';

  /// Veritabanı sürümü (şema değişikliklerinde artırılır)
  static const int _databaseVersion = 1;

  /// Harcamalar tablosunun adı
  static const String _tableName = 'harcamalar';

  /// Özel yapıcı metod - dışarıdan yeni instance oluşturulmasını engeller
  DatabaseHelper._privateConstructor();

  // ==================== NATIVE (MOBİL/MASAÜSTÜ) PLATFORM METOTLARI ====================

  /// Veritabanı getter'ı - veritabanı henüz açılmamışsa başlatır (lazy initialization)
  Future<Database> get database async {
    // Veritabanı zaten açıksa mevcut referansı döndür
    if (_database != null) return _database!;

    // Veritabanı henüz açılmamışsa başlat
    _database = await _initDatabase();
    return _database!;
  }

  /// Veritabanını başlatır ve tabloları oluşturur
  /// Veritabanı dosyası cihazın varsayılan veritabanı dizininde oluşturulur
  Future<Database> _initDatabase() async {
    try {
      // Veritabanı dosya yolunu oluştur
      final String databasesPath = await getDatabasesPath();
      final String path = join(databasesPath, _databaseName);

      // Veritabanını aç veya oluştur
      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    } catch (e) {
      // Veritabanı başlatma hatası durumunda hata fırlat
      throw Exception('Veritabanı başlatılırken hata oluştu: $e');
    }
  }

  /// Veritabanı ilk kez oluşturulduğunda çağrılır
  /// Harcamalar tablosunu oluşturur
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        baslik TEXT NOT NULL,
        miktar REAL NOT NULL,
        kategori TEXT NOT NULL,
        tarih TEXT NOT NULL
      )
    ''');
  }

  // ==================== CRUD İŞLEMLERİ (Platform-bağımsız) ====================

  /// Yeni bir harcama kaydı ekler
  /// Başarılı olursa eklenen kaydın id'sini döndürür
  Future<int> harcamaEkle(Expense expense) async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listeye ekle
        _webIdCounter++;
        final Map<String, dynamic> row = expense.toMap();
        row['id'] = _webIdCounter;
        _webStorage.add(Map<String, dynamic>.from(row));
        return _webIdCounter;
      } else {
        // Native: SQLite veritabanına ekle
        final Database db = await database;
        final Map<String, dynamic> row = expense.toMap();
        row.remove('id');
        return await db.insert(_tableName, row);
      }
    } catch (e) {
      throw Exception('Harcama eklenirken hata oluştu: $e');
    }
  }

  /// Tüm harcamaları tarihe göre azalan sırada getirir (en yeni en üstte)
  Future<List<Expense>> tumHarcamalariGetir() async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listeden getir ve tarihe göre sırala
        final List<Map<String, dynamic>> sortedList =
            List<Map<String, dynamic>>.from(_webStorage);
        sortedList.sort(
            (a, b) => (b['tarih'] as String).compareTo(a['tarih'] as String));

        return sortedList.map((map) => Expense.fromMap(map)).toList();
      } else {
        // Native: SQLite'tan sorgula
        final Database db = await database;
        final List<Map<String, dynamic>> maps = await db.query(
          _tableName,
          orderBy: 'tarih DESC',
        );

        return List.generate(maps.length, (index) {
          return Expense.fromMap(maps[index]);
        });
      }
    } catch (e) {
      throw Exception('Harcamalar getirilirken hata oluştu: $e');
    }
  }

  /// Belirli bir kategoriye göre harcamaları getirir
  /// Tarihe göre azalan sırada sıralanır
  Future<List<Expense>> kategoriyeGoreGetir(String kategori) async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listeden filtrele
        final List<Map<String, dynamic>> filtered =
            _webStorage.where((map) => map['kategori'] == kategori).toList();
        filtered.sort(
            (a, b) => (b['tarih'] as String).compareTo(a['tarih'] as String));

        return filtered.map((map) => Expense.fromMap(map)).toList();
      } else {
        // Native: SQLite'tan sorgula
        final Database db = await database;
        final List<Map<String, dynamic>> maps = await db.query(
          _tableName,
          where: 'kategori = ?',
          whereArgs: [kategori],
          orderBy: 'tarih DESC',
        );

        return List.generate(maps.length, (index) {
          return Expense.fromMap(maps[index]);
        });
      }
    } catch (e) {
      throw Exception(
          'Kategoriye göre harcamalar getirilirken hata oluştu: $e');
    }
  }

  /// Mevcut bir harcama kaydını günceller
  /// Başarılı olursa güncellenen satır sayısını döndürür
  Future<int> harcamaGuncelle(Expense expense) async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listede güncelle
        final int index =
            _webStorage.indexWhere((map) => map['id'] == expense.id);
        if (index != -1) {
          _webStorage[index] = expense.toMap();
          return 1;
        }
        return 0;
      } else {
        // Native: SQLite'ta güncelle
        final Database db = await database;
        return await db.update(
          _tableName,
          expense.toMap(),
          where: 'id = ?',
          whereArgs: [expense.id],
        );
      }
    } catch (e) {
      throw Exception('Harcama güncellenirken hata oluştu: $e');
    }
  }

  /// Belirli bir id'ye sahip harcamayı siler
  /// Başarılı olursa silinen satır sayısını döndürür
  Future<int> harcamaSil(int id) async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listeden sil
        final int lengthBefore = _webStorage.length;
        _webStorage.removeWhere((map) => map['id'] == id);
        return lengthBefore - _webStorage.length;
      } else {
        // Native: SQLite'tan sil
        final Database db = await database;
        return await db.delete(
          _tableName,
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    } catch (e) {
      throw Exception('Harcama silinirken hata oluştu: $e');
    }
  }

  /// Tüm harcamaların toplam miktarını hesaplar
  /// Hiç harcama yoksa 0.0 döndürür
  Future<double> toplamHarcamaGetir() async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listeden toplam hesapla
        if (_webStorage.isEmpty) return 0.0;
        double toplam = 0.0;
        for (final row in _webStorage) {
          toplam += (row['miktar'] as num).toDouble();
        }
        return toplam;
      } else {
        // Native: SQL SUM fonksiyonu ile toplam miktarı hesapla
        final Database db = await database;
        final List<Map<String, dynamic>> result = await db.rawQuery(
          'SELECT SUM(miktar) as toplam FROM $_tableName',
        );

        final dynamic toplam = result.first['toplam'];
        return toplam != null ? (toplam as num).toDouble() : 0.0;
      }
    } catch (e) {
      throw Exception('Toplam harcama hesaplanırken hata oluştu: $e');
    }
  }

  /// Her kategorinin toplam harcama miktarını hesaplar
  /// Sonuç Map<String, double> formatında döndürülür (kategori: toplam)
  Future<Map<String, double>> kategoriToplamlariniGetir() async {
    try {
      if (kIsWeb) {
        // Web: bellek içi listeden kategori toplamlarını hesapla
        final Map<String, double> kategoriToplamlari = {};
        for (final row in _webStorage) {
          final String kategori = row['kategori'] as String;
          final double miktar = (row['miktar'] as num).toDouble();
          kategoriToplamlari[kategori] =
              (kategoriToplamlari[kategori] ?? 0.0) + miktar;
        }
        return kategoriToplamlari;
      } else {
        // Native: SQL GROUP BY ile kategori toplamlarını hesapla
        final Database db = await database;
        final List<Map<String, dynamic>> result = await db.rawQuery(
          'SELECT kategori, SUM(miktar) as toplam FROM $_tableName GROUP BY kategori',
        );

        final Map<String, double> kategoriToplamlari = {};
        for (final row in result) {
          final String kategori = row['kategori'] as String;
          final dynamic toplam = row['toplam'];
          kategoriToplamlari[kategori] =
              toplam != null ? (toplam as num).toDouble() : 0.0;
        }

        return kategoriToplamlari;
      }
    } catch (e) {
      throw Exception('Kategori toplamları hesaplanırken hata oluştu: $e');
    }
  }

  /// Son 6 ayın (içinde bulunulan ay dahil) harcama toplamlarını hesaplar
  /// Harcama yapılmamış aylar da 0.0 olarak sonuca dahil edilir
  /// Sonuç eskiden yeniye doğru sıralanır: [{'ay': DateTime, 'toplam': double}, ...]
  Future<List<Map<String, dynamic>>> sonAltiAyToplamlariniGetir() async {
    try {
      // Son 6 ayın başlangıç tarihlerini oluştur (eskiden yeniye)
      final DateTime simdi = DateTime.now();
      final List<DateTime> aylar = List.generate(6, (index) {
        final int ayFarki = 5 - index;
        return DateTime(simdi.year, simdi.month - ayFarki, 1);
      });

      // Her ay için anahtar oluşturan yardımcı fonksiyon: 'YYYY-MM'
      String ayAnahtari(DateTime tarih) =>
          '${tarih.year}-${tarih.month.toString().padLeft(2, '0')}';

      // Ay anahtarı -> toplam haritası (başlangıçta tüm aylar 0.0)
      final Map<String, double> aylikToplamlar = {
        for (final ay in aylar) ayAnahtari(ay): 0.0,
      };

      if (kIsWeb) {
        // Web: bellek içi listeden ay bazlı toplamları hesapla
        for (final row in _webStorage) {
          final DateTime tarih = DateTime.parse(row['tarih'] as String);
          final String anahtar =
              ayAnahtari(DateTime(tarih.year, tarih.month, 1));
          if (aylikToplamlar.containsKey(anahtar)) {
            aylikToplamlar[anahtar] =
                aylikToplamlar[anahtar]! + (row['miktar'] as num).toDouble();
          }
        }
      } else {
        // Native: SQLite'tan strftime ile ay bazlı GROUP BY sorgusu
        final Database db = await database;
        final DateTime ilkAy = aylar.first;
        final List<Map<String, dynamic>> result = await db.rawQuery('''
          SELECT strftime('%Y-%m', tarih) as ay, SUM(miktar) as toplam
          FROM $_tableName
          WHERE tarih >= ?
          GROUP BY ay
        ''', [ilkAy.toIso8601String()]);

        for (final row in result) {
          final String anahtar = row['ay'] as String;
          if (aylikToplamlar.containsKey(anahtar)) {
            final dynamic toplam = row['toplam'];
            aylikToplamlar[anahtar] =
                toplam != null ? (toplam as num).toDouble() : 0.0;
          }
        }
      }

      // Sonucu eskiden yeniye sıralı liste olarak döndür
      return aylar
          .map((ay) => {
                'ay': ay,
                'toplam': aylikToplamlar[ayAnahtari(ay)] ?? 0.0,
              })
          .toList();
    } catch (e) {
      throw Exception('Aylık toplamlar hesaplanırken hata oluştu: $e');
    }
  }
}
