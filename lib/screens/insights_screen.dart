/// İstatistikler Ekranı (Insights Screen)
/// Kategori bazlı harcama dağılımını pasta grafik, son 6 ayın harcama
/// trendini ise çubuk grafik olarak gösterir.

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/category_utils.dart';

/// Ay numarasından (1-12) kısa Türkçe ay adı döndürür
/// intl'in locale verisini başlatmaya gerek kalmadan kullanmak için
/// elle tanımlanmış sabit bir liste kullanılır.
const List<String> _kisaAyAdlari = [
  'Oca',
  'Şub',
  'Mar',
  'Nis',
  'May',
  'Haz',
  'Tem',
  'Ağu',
  'Eyl',
  'Eki',
  'Kas',
  'Ara',
];

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  /// Son 6 ayın aylık toplamları (ay başına bir kayıt)
  late Future<List<Map<String, dynamic>>> _aylikToplamlarFuture;

  @override
  void initState() {
    super.initState();
    _aylikToplamlarFuture =
        context.read<ExpenseProvider>().sonAltiAyToplamlariniGetir();
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseProvider provider = context.watch<ExpenseProvider>();
    final Map<String, double> kategoriToplamlari = provider.kategoriToplamlari;
    final double genelToplam = provider.toplamHarcama;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'İstatistikler',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kategori Dağılımı',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12.0),
            if (kategoriToplamlari.isEmpty)
              _bosDurum('Henüz gösterilecek veri yok')
            else
              _KategoriPastaGrafik(
                kategoriToplamlari: kategoriToplamlari,
                genelToplam: genelToplam,
              ),
            const SizedBox(height: 32.0),
            const Text(
              'Son 6 Ay',
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12.0),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _aylikToplamlarFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return _bosDurum('Aylık veriler yüklenemedi');
                }
                final List<Map<String, dynamic>> aylikVeri =
                    snapshot.data ?? [];
                if (aylikVeri.every((ay) => (ay['toplam'] as double) == 0)) {
                  return _bosDurum('Son 6 ayda harcama bulunmuyor');
                }
                return _AylikCubukGrafik(aylikVeri: aylikVeri);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bosDurum(String mesaj) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40.0),
      alignment: Alignment.center,
      child: Text(
        mesaj,
        style: TextStyle(color: Colors.grey.shade500, fontSize: 14.0),
      ),
    );
  }
}

/// Kategori dağılımını gösteren pasta grafik + lejant
class _KategoriPastaGrafik extends StatelessWidget {
  final Map<String, double> kategoriToplamlari;
  final double genelToplam;

  const _KategoriPastaGrafik({
    required this.kategoriToplamlari,
    required this.genelToplam,
  });

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, double>> girdiler =
        kategoriToplamlari.entries.toList();

    return Column(
      children: [
        SizedBox(
          height: 200.0,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2.0,
              centerSpaceRadius: 40.0,
              sections: girdiler.map((girdi) {
                final double oran =
                    genelToplam > 0 ? girdi.value / genelToplam : 0;
                return PieChartSectionData(
                  value: girdi.value,
                  color: getCategoryColor(girdi.key),
                  title: '${(oran * 100).toStringAsFixed(0)}%',
                  radius: 60.0,
                  titleStyle: const TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        // Lejant
        Wrap(
          spacing: 12.0,
          runSpacing: 8.0,
          alignment: WrapAlignment.center,
          children: girdiler.map((girdi) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10.0,
                  height: 10.0,
                  decoration: BoxDecoration(
                    color: getCategoryColor(girdi.key),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6.0),
                Text(
                  '${girdi.key}: ₺${girdi.value.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 12.0),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Son 6 ayın harcama toplamlarını gösteren çubuk grafik
class _AylikCubukGrafik extends StatelessWidget {
  final List<Map<String, dynamic>> aylikVeri;

  const _AylikCubukGrafik({required this.aylikVeri});

  @override
  Widget build(BuildContext context) {
    final double maxDeger = aylikVeri
        .map((ay) => ay['toplam'] as double)
        .fold(0.0, (a, b) => a > b ? a : b);
    final double tavan = maxDeger <= 0 ? 100.0 : maxDeger * 1.2;

    return SizedBox(
      height: 220.0,
      child: BarChart(
        BarChartData(
          maxY: tavan,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final int index = value.toInt();
                  if (index < 0 || index >= aylikVeri.length) {
                    return const SizedBox.shrink();
                  }
                  final DateTime ay = aylikVeri[index]['ay'] as DateTime;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _kisaAyAdlari[ay.month - 1],
                      style: const TextStyle(fontSize: 11.0),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(aylikVeri.length, (index) {
            final double toplam = aylikVeri[index]['toplam'] as double;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: toplam,
                  color: const Color(0xFF6A1B9A),
                  width: 22.0,
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
