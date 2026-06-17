/// Animasyonlu Harcama Kartı (Animated Expense Card)
/// ExpenseCard'ı sarmalayarak liste içine girişte hafif bir
/// solma + yukarıdan kayma animasyonu ekler.
/// Sadece widget ilk kez oluşturulduğunda (yani gerçekten yeni bir
/// kart eklendiğinde) çalışır; mevcut kartlar yeniden build edildiğinde
/// tekrar tetiklenmez (bunun için listede ValueKey(expense.id) kullanılmalıdır).

import 'package:flutter/material.dart';

class AnimatedExpenseCard extends StatefulWidget {
  /// Animasyonla gösterilecek alt widget (genellikle bir ExpenseCard)
  final Widget child;

  /// AnimatedExpenseCard yapıcı metodu
  const AnimatedExpenseCard({super.key, required this.child});

  @override
  State<AnimatedExpenseCard> createState() => _AnimatedExpenseCardState();
}

class _AnimatedExpenseCardState extends State<AnimatedExpenseCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _kayma;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _kayma = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Kart oluşturulduğunda animasyonu başlat
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _kayma,
        child: widget.child,
      ),
    );
  }
}
