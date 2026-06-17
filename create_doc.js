const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  AlignmentType, HeadingLevel, BorderStyle, WidthType, ShadingType,
  PageNumber, Header, Footer, PageBreak
} = require('docx');
const fs = require('fs');

const PURPLE = "6A1B9A";
const LIGHT_PURPLE = "EDE7F6";
const CODE_BG = "F5F5F5";
const BORDER = { style: BorderStyle.SINGLE, size: 1, color: "CCCCCC" };
const BORDERS = { top: BORDER, bottom: BORDER, left: BORDER, right: BORDER };
const NO_BORDER = { style: BorderStyle.NONE, size: 0, color: "FFFFFF" };
const NO_BORDERS = { top: NO_BORDER, bottom: NO_BORDER, left: NO_BORDER, right: NO_BORDER };

function heading(text) {
  return new Paragraph({
    children: [new TextRun({ text, bold: true, size: 28, color: PURPLE, font: "Arial" })],
    spacing: { before: 300, after: 120 },
    border: { bottom: { style: BorderStyle.SINGLE, size: 4, color: PURPLE, space: 4 } },
  });
}

function subheading(text) {
  return new Paragraph({
    children: [new TextRun({ text, bold: true, size: 24, color: "444444", font: "Arial" })],
    spacing: { before: 200, after: 80 },
  });
}

function para(text) {
  return new Paragraph({
    children: [new TextRun({ text, size: 22, font: "Arial" })],
    spacing: { before: 60, after: 60 },
  });
}

function screenshotPlaceholder(label) {
  return new Table({
    width: { size: 9026, type: WidthType.DXA },
    columnWidths: [9026],
    rows: [
      new TableRow({
        children: [
          new TableCell({
            borders: BORDERS,
            width: { size: 9026, type: WidthType.DXA },
            shading: { fill: "F3E5F5", type: ShadingType.CLEAR },
            margins: { top: 400, bottom: 400, left: 200, right: 200 },
            children: [
              new Paragraph({
                alignment: AlignmentType.CENTER,
                children: [new TextRun({ text: `[ ${label} ]`, size: 22, color: PURPLE, bold: true, font: "Arial" })],
              }),
              new Paragraph({
                alignment: AlignmentType.CENTER,
                children: [new TextRun({ text: "(Ekran goruntusunu buraya ekleyin)", size: 18, color: "888888", italics: true, font: "Arial" })],
              }),
            ],
          }),
        ],
      }),
    ],
  });
}

function codeBlock(lines) {
  const rows = lines.map(line =>
    new TableRow({
      children: [
        new TableCell({
          borders: NO_BORDERS,
          width: { size: 9026, type: WidthType.DXA },
          shading: { fill: "F5F5F5", type: ShadingType.CLEAR },
          margins: { top: 0, bottom: 0, left: 160, right: 160 },
          children: [
            new Paragraph({
              children: [new TextRun({ text: line || " ", size: 16, font: "Courier New", color: "212121" })],
              spacing: { before: 0, after: 0, line: 240, lineRule: "exact" },
            }),
          ],
        }),
      ],
    })
  );
  return new Table({
    width: { size: 9026, type: WidthType.DXA },
    columnWidths: [9026],
    rows,
    borders: { top: BORDER, bottom: BORDER, left: BORDER, right: BORDER, insideH: NO_BORDER, insideV: NO_BORDER },
  });
}

function spacer() {
  return new Paragraph({ children: [new TextRun(" ")], spacing: { before: 80, after: 80 } });
}

function pageBreak() {
  return new Paragraph({ children: [new PageBreak()] });
}

// ─── COVER PAGE ───────────────────────────────────────────────────────────────
const coverPage = [
  new Paragraph({ children: [new TextRun(" ")], spacing: { before: 1440 } }),
  new Paragraph({
    alignment: AlignmentType.CENTER,
    children: [new TextRun({ text: "KİŞİSEL FİNANS TAKİPÇİSİ", bold: true, size: 56, color: PURPLE, font: "Arial" })],
    spacing: { before: 200, after: 200 },
  }),
  new Paragraph({
    alignment: AlignmentType.CENTER,
    children: [new TextRun({ text: "Mobil Programlama Final Projesi", size: 32, color: "555555", font: "Arial" })],
    spacing: { before: 100, after: 600 },
  }),
  new Table({
    width: { size: 6000, type: WidthType.DXA },
    columnWidths: [2400, 3600],
    rows: [
      ["Öğrenci Adı Soyadı", "Ömer Kaya"],
      ["Öğrenci Numarası", "23040301022"],
      ["Ders Adı", "Mobil Programlama"],
      ["Proje Konusu", "Kişisel Finans Takipçisi"],
      ["Kullanılan Teknolojiler", "Flutter, Dart, SQLite"],
      ["Tarih", "2025-2026 Bahar Dönemi"],
    ].map(([key, val]) =>
      new TableRow({
        children: [
          new TableCell({
            borders: BORDERS,
            width: { size: 2400, type: WidthType.DXA },
            shading: { fill: LIGHT_PURPLE, type: ShadingType.CLEAR },
            margins: { top: 80, bottom: 80, left: 120, right: 120 },
            children: [new Paragraph({ children: [new TextRun({ text: key, bold: true, size: 20, font: "Arial" })] })],
          }),
          new TableCell({
            borders: BORDERS,
            width: { size: 3600, type: WidthType.DXA },
            margins: { top: 80, bottom: 80, left: 120, right: 120 },
            children: [new Paragraph({ children: [new TextRun({ text: val, size: 20, font: "Arial" })] })],
          }),
        ],
      })
    ),
  }),
  pageBreak(),
];

// ─── SAYFA 2: ANA EKRAN ───────────────────────────────────────────────────────
const homeScreenCode = [
  "class HomeScreen extends StatefulWidget {",
  "  const HomeScreen({super.key});",
  "  @override",
  "  State<HomeScreen> createState() => _HomeScreenState();",
  "}",
  "",
  "class _HomeScreenState extends State<HomeScreen> {",
  "  bool _aramaAcik = false;",
  "  final TextEditingController _aramaController = TextEditingController();",
  "",
  "  Future<void> _harcamaSil(int id) async {",
  "    final Expense? silinenHarcama = await provider.harcamaSil(id);",
  "    ScaffoldMessenger.of(context).showSnackBar(",
  "      SnackBar(",
  "        content: const Text('Harcama silindi'),",
  "        action: SnackBarAction(",
  "          label: 'GERİ AL',",
  "          onPressed: () => provider.harcamaEkle(silinenHarcama!),",
  "        ),",
  "      ),",
  "    );",
  "  }",
  "",
  "  @override",
  "  Widget build(BuildContext context) {",
  "    final provider = context.watch<ExpenseProvider>();",
  "    return Scaffold(",
  "      appBar: AppBar(",
  "        title: const Text('Finans Takipçisi'),",
  "        actions: [",
  "          IconButton(icon: const Icon(Icons.search), onPressed: ...),",
  "          IconButton(icon: const Icon(Icons.bar_chart), onPressed: ...),",
  "          IconButton(icon: const Icon(Icons.dark_mode), onPressed: ...),",
  "        ],",
  "      ),",
  "      body: Column(children: [",
  "        SummaryCard(toplamHarcama: provider.toplamHarcama),",
  "        CategoryFilter(onCategorySelected: provider.kategoriSec),",
  "        Expanded(",
  "          child: ListView.builder(",
  "            itemCount: harcamalar.length,",
  "            itemBuilder: (ctx, i) => AnimatedExpenseCard(",
  "              child: ExpenseCard(",
  "                expense: harcamalar[i],",
  "                onEdit: () => _harcamaEkraniniAc(expense: harcamalar[i]),",
  "                onDelete: () => _harcamaSil(harcamalar[i].id!),",
  "              ),",
  "            ),",
  "          ),",
  "        ),",
  "      ]),",
  "      floatingActionButton: FloatingActionButton.extended(",
  "        onPressed: () => _harcamaEkraniniAc(),",
  "        icon: const Icon(Icons.add),",
  "        label: const Text('Harcama Ekle'),",
  "      ),",
  "    );",
  "  }",
  "}",
];

const homeScreenPage = [
  heading("1. Ana Ekran (home_screen.dart)"),
  para("Ana ekran; özet kart, kategori filtresi ve harcama listesini gösterir. Arama, koyu/açık tema ve istatistik ekranına geçiş butonları AppBar üzerindedir. Silme işleminde geri alma (Undo) özelliği SnackBar ile sunulur."),
  spacer(),
  subheading("Ekran Görüntüsü"),
  screenshotPlaceholder("Ana Ekran - Harcama Listesi"),
  spacer(),
  subheading("Kod"),
  codeBlock(homeScreenCode),
  pageBreak(),
];

// ─── SAYFA 3: EKLEME/DÜZENLEME EKRANI ────────────────────────────────────────
const addEditCode = [
  "class AddEditExpenseScreen extends StatefulWidget {",
  "  final Expense? expense; // null ise ekleme modu",
  "  const AddEditExpenseScreen({super.key, this.expense});",
  "  @override",
  "  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();",
  "}",
  "",
  "class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {",
  "  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();",
  "  late TextEditingController _baslikController;",
  "  late TextEditingController _miktarController;",
  "  String _seciliKategori = 'Market';",
  "  DateTime _seciliTarih = DateTime.now();",
  "",
  "  Future<void> _kaydet() async {",
  "    if (!_formKey.currentState!.validate()) return;",
  "    final harcama = Expense(",
  "      id: _duzenleModu ? widget.expense!.id : null,",
  "      baslik: _baslikController.text.trim(),",
  "      miktar: double.parse(_miktarController.text.replaceAll(',', '.')),",
  "      kategori: _seciliKategori,",
  "      tarih: _seciliTarih,",
  "    );",
  "    if (_duzenleModu) {",
  "      await provider.harcamaGuncelle(harcama);",
  "    } else {",
  "      await provider.harcamaEkle(harcama);",
  "    }",
  "    if (mounted) Navigator.pop(context, true);",
  "  }",
  "",
  "  // Form doğrulama kuralları:",
  "  // Başlık: boş olamaz, min 2 karakter",
  "  // Tutar: boş olamaz, sayısal, 0'dan büyük, max 1.000.000",
  "  // Kategori: seçilmemiş olamaz",
  "}",
];

const addEditPage = [
  heading("2. Harcama Ekleme / Düzenleme Ekranı (add_edit_expense_screen.dart)"),
  para("Hem yeni harcama ekleme hem de mevcut harcamayı düzenleme işlevi aynı ekranda yönetilir. Form doğrulama (validation), tarih seçici ve kategori dropdown içerir. Kaydetme sırasında yükleniyor göstergesi gösterilir."),
  spacer(),
  subheading("Ekran Görüntüsü"),
  screenshotPlaceholder("Harcama Ekleme Ekranı"),
  spacer(),
  subheading("Kod"),
  codeBlock(addEditCode),
  pageBreak(),
];

// ─── SAYFA 4: İSTATİSTİKLER EKRANI ───────────────────────────────────────────
const insightsCode = [
  "class InsightsScreen extends StatefulWidget {",
  "  const InsightsScreen({super.key});",
  "}",
  "",
  "class _InsightsScreenState extends State<InsightsScreen> {",
  "  late Future<List<Map<String, dynamic>>> _aylikToplamlarFuture;",
  "",
  "  @override",
  "  void initState() {",
  "    super.initState();",
  "    _aylikToplamlarFuture =",
  "        context.read<ExpenseProvider>().sonAltiAyToplamlariniGetir();",
  "  }",
  "",
  "  @override",
  "  Widget build(BuildContext context) {",
  "    final provider = context.watch<ExpenseProvider>();",
  "    return Scaffold(",
  "      appBar: AppBar(title: const Text('Istatistikler')),",
  "      body: SingleChildScrollView(child: Column(children: [",
  "        // Pasta Grafik - Kategori Dagilimi",
  "        PieChart(PieChartData(",
  "          sections: kategoriToplamlari.entries.map((e) =>",
  "            PieChartSectionData(",
  "              value: e.value,",
  "              color: getCategoryColor(e.key),",
  "              title: '${(e.value/genelToplam*100).toStringAsFixed(0)}%',",
  "            )",
  "          ).toList(),",
  "        )),",
  "        // Cubuk Grafik - Son 6 Ay",
  "        FutureBuilder(",
  "          future: _aylikToplamlarFuture,",
  "          builder: (ctx, snapshot) {",
  "            if (snapshot.connectionState != ConnectionState.done)",
  "              return CircularProgressIndicator();",
  "            return BarChart(BarChartData(",
  "              barGroups: List.generate(aylikVeri.length, (i) =>",
  "                BarChartGroupData(x: i, barRods: [",
  "                  BarChartRodData(toY: aylikVeri[i]['toplam'],",
  "                    color: const Color(0xFF6A1B9A), width: 22),",
  "                ]),",
  "              ),",
  "            ));",
  "          },",
  "        ),",
  "      ])),",
  "    );",
  "  }",
  "}",
];

const insightsPage = [
  heading("3. İstatistikler Ekranı (insights_screen.dart)"),
  para("Kategori bazlı harcama dağılımını pasta grafik (fl_chart), son 6 ayın trendini çubuk grafik olarak görselleştirir. Veri yoksa boş durum mesajı gösterilir."),
  spacer(),
  subheading("Ekran Görüntüsü"),
  screenshotPlaceholder("İstatistikler Ekranı - Grafik Görünümü"),
  spacer(),
  subheading("Kod"),
  codeBlock(insightsCode),
  pageBreak(),
];

// ─── SAYFA 5: VERİTABANI ─────────────────────────────────────────────────────
const dbCode = [
  "class DatabaseHelper {",
  "  static final DatabaseHelper instance =",
  "      DatabaseHelper._privateConstructor();",
  "  static Database? _database;",
  "  static const String _tableName = 'harcamalar';",
  "",
  "  Future<Database> get database async {",
  "    if (_database != null) return _database!;",
  "    _database = await _initDatabase();",
  "    return _database!;",
  "  }",
  "",
  "  Future<Database> _initDatabase() async {",
  "    final path = join(await getDatabasesPath(), 'finans_takipci.db');",
  "    return await openDatabase(path, version: 1, onCreate: _onCreate);",
  "  }",
  "",
  "  Future<void> _onCreate(Database db, int version) async {",
  "    await db.execute('''",
  "      CREATE TABLE harcamalar (",
  "        id       INTEGER PRIMARY KEY AUTOINCREMENT,",
  "        baslik   TEXT    NOT NULL,",
  "        miktar   REAL    NOT NULL,",
  "        kategori TEXT    NOT NULL,",
  "        tarih    TEXT    NOT NULL",
  "      )''');",
  "  }",
  "",
  "  Future<int>          harcamaEkle(Expense e)    => db.insert(_tableName, e.toMap());",
  "  Future<List<Expense>> tumHarcamalariGetir()    => db.query(_tableName, orderBy: 'tarih DESC');",
  "  Future<int>          harcamaGuncelle(Expense e) => db.update(_tableName, e.toMap(), where: 'id=?', whereArgs: [e.id]);",
  "  Future<int>          harcamaSil(int id)         => db.delete(_tableName, where: 'id=?', whereArgs: [id]);",
  "",
  "  // Kategori toplamları (GROUP BY)",
  "  Future<Map<String,double>> kategoriToplamlariniGetir() async {",
  "    final result = await db.rawQuery(",
  "      'SELECT kategori, SUM(miktar) as toplam FROM harcamalar GROUP BY kategori');",
  "    return { for (var r in result) r['kategori'] as String:",
  "                               (r['toplam'] as num).toDouble() };",
  "  }",
  "",
  "  // Son 6 ayin aylik toplamları (strftime ile GROUP BY)",
  "  Future<List<Map<String,dynamic>>> sonAltiAyToplamlariniGetir() async {",
  "    final result = await db.rawQuery('''",
  "      SELECT strftime('%Y-%m', tarih) as ay, SUM(miktar) as toplam",
  "      FROM harcamalar WHERE tarih >= ? GROUP BY ay''', [ilkAy]);",
  "    ...",
  "  }",
  "}",
];

const dbPage = [
  heading("4. Veritabanı Katmanı (database_helper.dart)"),
  para("Singleton tasarım deseni ile uygulama boyunca tek bir veritabanı bağlantısı kullanılır. SQLite tablosu AUTOINCREMENT ile id üretir. CRUD işlemlerine ek olarak SQL GROUP BY ile kategori ve aylık toplamlar hesaplanır."),
  spacer(),
  subheading("Ekran Görüntüsü"),
  screenshotPlaceholder("Veritabanı - SQLite Tablo Yapısı"),
  spacer(),
  subheading("Kod"),
  codeBlock(dbCode),
  pageBreak(),
];

// ─── SAYFA 6: MODEL + PROVIDER ───────────────────────────────────────────────
const modelCode = [
  "class Expense {",
  "  final int?    id;",
  "  final String  baslik;",
  "  final double  miktar;",
  "  final String  kategori;",
  "  final DateTime tarih;",
  "",
  "  static const List<String> kategoriler = [",
  "    'Market','Fatura','Kira','Eglence','Ulasim','Saglik','Diger'",
  "  ];",
  "",
  "  Map<String, dynamic> toMap() => {",
  "    'id': id, 'baslik': baslik, 'miktar': miktar,",
  "    'kategori': kategori, 'tarih': tarih.toIso8601String(),",
  "  };",
  "",
  "  factory Expense.fromMap(Map<String, dynamic> map) => Expense(",
  "    id:       map['id'] as int?,",
  "    baslik:   map['baslik'] as String,",
  "    miktar:   (map['miktar'] as num).toDouble(),",
  "    kategori: map['kategori'] as String,",
  "    tarih:    DateTime.parse(map['tarih'] as String),",
  "  );",
  "}",
];

const providerCode = [
  "class ExpenseProvider extends ChangeNotifier {",
  "  final DatabaseHelper _db = DatabaseHelper.instance;",
  "  List<Expense> _harcamalar = [];",
  "  String? _seciliKategori;",
  "  String  _aramaMetni = '';",
  "  bool    _yukleniyor = true;",
  "  ThemeMode _themeMode = ThemeMode.light;",
  "",
  "  // Filtrelenmiş liste (kategori + arama)",
  "  List<Expense> get filtrelenmisHarcamalar =>",
  "    _harcamalar.where((h) {",
  "      final katUyumlu = _seciliKategori == null || h.kategori == _seciliKategori;",
  "      final aramaUyumlu = _aramaMetni.isEmpty ||",
  "          h.baslik.toLowerCase().contains(_aramaMetni.toLowerCase());",
  "      return katUyumlu && aramaUyumlu;",
  "    }).toList();",
  "",
  "  double get toplamHarcama =>",
  "      _harcamalar.fold(0.0, (t, h) => t + h.miktar);",
  "",
  "  Future<void> verileriYukle() async {",
  "    _yukleniyor = true; notifyListeners();",
  "    _harcamalar = await _db.tumHarcamalariGetir();",
  "    _yukleniyor = false; notifyListeners();",
  "  }",
  "",
  "  Future<void> harcamaEkle(Expense h)     async { await _db.harcamaEkle(h);     await verileriYukle(); }",
  "  Future<void> harcamaGuncelle(Expense h) async { await _db.harcamaGuncelle(h); await verileriYukle(); }",
  "  Future<Expense?> harcamaSil(int id)     async { ... await _db.harcamaSil(id); await verileriYukle(); }",
  "",
  "  void kategoriSec(String? k) { _seciliKategori = k; notifyListeners(); }",
  "  void aramaMetniDegisti(String m) { _aramaMetni = m; notifyListeners(); }",
  "  Future<void> temaDegistir() async { _themeMode = ...; notifyListeners(); }",
  "}",
];

const modelProviderPage = [
  heading("5. Model ve Provider (expense_model.dart / expense_provider.dart)"),
  subheading("5.1 Expense Model"),
  para("Harcama verilerini temsil eden model sınıfı. toMap() ile SQLite'a yazılır, fromMap() ile okunur. copyWith() geri alma (undo) işlemi için kullanılır."),
  codeBlock(modelCode),
  spacer(),
  subheading("5.2 Expense Provider (State Yönetimi)"),
  para("ChangeNotifier tabanlı state yönetimi. Tüm CRUD, filtre, arama ve tema işlemleri buradan yönetilir. Ekranlar context.watch ile otomatik güncellenir."),
  codeBlock(providerCode),
  pageBreak(),
];

// ─── SAYFA 7: PROJE YAPISI ────────────────────────────────────────────────────
const projectStructurePage = [
  heading("6. Proje Yapısı ve Genel Değerlendirme"),
  subheading("6.1 Klasör Yapısı"),
  codeBlock([
    "lib/",
    "├── main.dart                    // Uygulama giriş noktası, tema yapılandırması",
    "├── models/",
    "│   └── expense_model.dart       // Expense veri modeli",
    "├── providers/",
    "│   └── expense_provider.dart    // ChangeNotifier ile state yönetimi",
    "├── screens/",
    "│   ├── home_screen.dart         // Ana ekran (liste, filtre, arama)",
    "│   ├── add_edit_expense_screen.dart  // Ekleme/düzenleme formu",
    "│   └── insights_screen.dart     // Grafik istatistikler",
    "├── services/",
    "│   └── database_helper.dart     // SQLite CRUD işlemleri (Singleton)",
    "├── widgets/",
    "│   ├── expense_card.dart        // Harcama liste kartı",
    "│   ├── animated_expense_card.dart   // Animasyonlu kart sarmalayıcı",
    "│   ├── summary_card.dart        // Toplam özet kartı",
    "│   └── category_filter.dart     // Yatay kategori filtresi",
    "└── utils/",
    "    └── category_utils.dart      // Kategori ikonu ve renk yardımcıları",
  ]),
  spacer(),
  subheading("6.2 SQLite Tablo Yapısı"),
  codeBlock([
    "Tablo: harcamalar",
    "┌──────────┬───────────┬──────────────────────────────┐",
    "│ Sütun    │ Tip       │ Açıklama                     │",
    "├──────────┼───────────┼──────────────────────────────┤",
    "│ id       │ INTEGER   │ PRIMARY KEY AUTOINCREMENT     │",
    "│ baslik   │ TEXT      │ Harcama başlığı (NOT NULL)    │",
    "│ miktar   │ REAL      │ Tutar (TL, NOT NULL)          │",
    "│ kategori │ TEXT      │ Kategori adı (NOT NULL)       │",
    "│ tarih    │ TEXT      │ ISO 8601 tarih (NOT NULL)     │",
    "└──────────┴───────────┴──────────────────────────────┘",
  ]),
  spacer(),
  subheading("6.3 Hata Kontrolleri"),
  new Table({
    width: { size: 9026, type: WidthType.DXA },
    columnWidths: [3500, 5526],
    rows: [
      ["Form Doğrulama", "Başlık min 2 karakter, Tutar > 0 ve sayısal, Kategori zorunlu"],
      ["Veritabanı Hataları", "try/catch ile yakalanır, SnackBar ile kullanıcıya bildirilir"],
      ["Boş Liste Durumu", "Harcama yoksa açıklayıcı ikon + metin gösterilir"],
      ["Silme Geri Alma", "SnackBar ile 'Geri Al' seçeneği sunulur"],
      ["Yükleme Göstergesi", "Veri yüklenirken CircularProgressIndicator gösterilir"],
    ].map(([kontrol, aciklama], i) =>
      new TableRow({
        children: [
          new TableCell({
            borders: BORDERS,
            width: { size: 3500, type: WidthType.DXA },
            shading: { fill: i === 0 ? LIGHT_PURPLE : "FAFAFA", type: ShadingType.CLEAR },
            margins: { top: 80, bottom: 80, left: 120, right: 120 },
            children: [new Paragraph({ children: [new TextRun({ text: kontrol, bold: i === 0, size: 20, font: "Arial" })] })],
          }),
          new TableCell({
            borders: BORDERS,
            width: { size: 5526, type: WidthType.DXA },
            shading: { fill: i === 0 ? LIGHT_PURPLE : "FFFFFF", type: ShadingType.CLEAR },
            margins: { top: 80, bottom: 80, left: 120, right: 120 },
            children: [new Paragraph({ children: [new TextRun({ text: aciklama, bold: i === 0, size: 20, font: "Arial" })] })],
          }),
        ],
      })
    ),
  }),
];

// ─── BUILD DOCUMENT ───────────────────────────────────────────────────────────
const doc = new Document({
  sections: [{
    properties: {
      page: {
        size: { width: 11906, height: 16838 },
        margin: { top: 1134, right: 1134, bottom: 1134, left: 1134 },
      },
    },
    headers: {
      default: new Header({
        children: [
          new Paragraph({
            alignment: AlignmentType.RIGHT,
            children: [new TextRun({ text: "Kisisel Finans Takipcisi | Mobil Programlama Final Projesi", size: 16, color: "888888", font: "Arial" })],
            border: { bottom: { style: BorderStyle.SINGLE, size: 2, color: "DDDDDD", space: 4 } },
          }),
        ],
      }),
    },
    footers: {
      default: new Footer({
        children: [
          new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [
              new TextRun({ text: "Sayfa ", size: 16, color: "888888", font: "Arial" }),
              new TextRun({ children: [PageNumber.CURRENT], size: 16, color: "888888", font: "Arial" }),
            ],
            border: { top: { style: BorderStyle.SINGLE, size: 2, color: "DDDDDD", space: 4 } },
          }),
        ],
      }),
    },
    children: [
      ...coverPage,
      ...homeScreenPage,
      ...addEditPage,
      ...insightsPage,
      ...dbPage,
      ...modelProviderPage,
      ...projectStructurePage,
    ],
  }],
});

Packer.toBuffer(doc).then(buffer => {
  fs.writeFileSync("Ömerkaya_23040301022_Final_Projesi.docx", buffer);
  console.log("Basarili: Omerkaya_23040301022_Final_Projesi.docx olusturuldu");
}).catch(err => {
  console.error("Hata:", err);
  process.exit(1);
});
