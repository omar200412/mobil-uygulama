/// Harcama Modeli (Expense Model)
/// Bu dosya, uygulamadaki harcama verilerini temsil eden model sınıfını içerir.
/// SQLite veritabanı ile uyumlu Map dönüşüm metodlarına sahiptir.

class Expense {
  /// Harcamanın benzersiz kimliği (SQLite tarafından otomatik atanır)
  final int? id;

  /// Harcamanın başlığı (örn: "Market alışverişi")
  final String baslik;

  /// Harcama miktarı (TL cinsinden)
  final double miktar;

  /// Harcama kategorisi (Market, Fatura, Eğlence, Ulaşım, Sağlık, Diğer)
  final String kategori;

  /// Harcamanın yapıldığı tarih
  final DateTime tarih;

  /// Uygulamada kullanılan sabit kategori listesi
  static const List<String> kategoriler = [
    'Market',
    'Fatura',
    'Kira',
    'Eğlence',
    'Ulaşım',
    'Sağlık',
    'Diğer',
  ];

  /// Expense sınıfının yapıcı metodu (constructor)
  /// Tüm alanlar named parameter olarak alınır
  Expense({
    this.id,
    required this.baslik,
    required this.miktar,
    required this.kategori,
    required this.tarih,
  });

  /// Expense nesnesini SQLite için Map formatına dönüştürür
  /// Tarih ISO8601 string formatında saklanır
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'baslik': baslik,
      'miktar': miktar,
      'kategori': kategori,
      'tarih': tarih.toIso8601String(),
    };
  }

  /// Map verisinden Expense nesnesi oluşturan factory constructor
  /// Veritabanından okunan veriler bu metod ile Expense nesnesine dönüştürülür
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      baslik: map['baslik'] as String,
      miktar: (map['miktar'] as num).toDouble(),
      kategori: map['kategori'] as String,
      tarih: DateTime.parse(map['tarih'] as String),
    );
  }

  /// Expense nesnesinin kopyasını oluşturur (isteğe bağlı alan güncellemeleriyle)
  /// Geri alma (undo) işlemi gibi durumlarda kullanışlıdır
  Expense copyWith({
    int? id,
    String? baslik,
    double? miktar,
    String? kategori,
    DateTime? tarih,
  }) {
    return Expense(
      id: id ?? this.id,
      baslik: baslik ?? this.baslik,
      miktar: miktar ?? this.miktar,
      kategori: kategori ?? this.kategori,
      tarih: tarih ?? this.tarih,
    );
  }

  /// Harcama nesnesinin okunabilir string temsili
  @override
  String toString() {
    return 'Expense{id: $id, baslik: $baslik, miktar: $miktar, kategori: $kategori, tarih: $tarih}';
  }
}
