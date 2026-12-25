import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const YandexMusicYouApp());

class YandexMusicYouApp extends StatelessWidget {
  const YandexMusicYouApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFA820FF),
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'YandexMusic You',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isPlaying = false;
  int _moodIndex = 0;
  late final AnimationController _pulseCtrl;
  late final AnimationController _rotateCtrl;

  final List<String> _moods = ['Моя волна', 'Бодрый поток', 'Ночной вайб', 'Любимое'];
  final List<Map<String, dynamic>> _navItems = [
    {'icon': Icons.auto_awesome, 'label': 'Главная'},
    {'icon': Icons.music_note_rounded, 'label': 'Музыка'},
    {'icon': Icons.menu_book_rounded, 'label': 'Книги'},
    {'icon': Icons.favorite_rounded, 'label': 'Коллекция'},
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
    _rotateCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    super.dispose();
  }

  void _shakeWave() {
    setState(() {
      _moodIndex = (_moodIndex + 1) % _moods.length;
      _isPlaying = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 1),

            // 1. ФИОЛЕТОВАЯ СФЕРА "МОЯ ВОЛНА" + ЖЁЛТАЯ КНОПКА PLAY НА НИЖНЕМ КРАЮ
            Center(
              child: SizedBox(
                width: 280,
                height: 295,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, __) => Transform.scale(
                        scale: _isPlaying ? 1.0 + (_pulseCtrl.value * 0.12) : 0.96,
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFA820FF).withOpacity(_isPlaying ? 0.5 : 0.25),
                                const Color(0xFFA820FF).withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: Listenable.merge([_pulseCtrl, _rotateCtrl]),
                      builder: (_, __) => Transform.rotate(
                        angle: _rotateCtrl.value * 2 * pi,
                        child: Transform.scale(
                          scale: _isPlaying ? 1.0 + (_pulseCtrl.value * 0.05) : 1.0,
                          child: Container(
                            width: 245,
                            height: 245,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(
                                colors: [Color(0xFFA820FF), Color(0xFFE0B0FF), Color(0xFF7B1FA2), Color(0xFFD59BFF), Color(0xFFA820FF)],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 245,
                      height: 245,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.35)]),
                      ),
                    ),
                    Positioned(
                      top: 88,
                      child: Text(
                        _moods[_moodIndex],
                        style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    Positioned(
                      bottom: 4,
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: FloatingActionButton(
                          onPressed: () => setState(() => _isPlaying = !_isPlaying),
                          backgroundColor: const Color(0xFFFFD600),
                          foregroundColor: Colors.black,
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          child: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 38),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(flex: 1),

            // 2. ВОЛНИСТАЯ СТРЕЛКА И "ВСТРЯХНУТЬ МОЮ ВОЛНУ" КАК НА МАКЕТЕ
            GestureDetector(
              onTap: _shakeWave,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(size: const Size(44, 34), painter: WaveArrowPainter()),
                    const SizedBox(height: 8),
                    const Text(
                      'Встряхнуть\nМою волну',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFFFD600), fontSize: 16, fontWeight: FontWeight.w700, height: 1.2),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(flex: 1),

            // 3. КАСТОМНАЯ ПАНЕЛЬ КАК НА РИСУНКЕ: ШИРОКАЯ ПИЛЮЛЯ + 3 ОТДЕЛЬНЫХ КВАДРАТА
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: Row(
                children: List.generate(_navItems.length, (index) {
                  final isSelected = _selectedIndex == index;
                  final item = _navItems[index];

                  if (isSelected) {
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 60,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(item['icon'], color: scheme.onSecondaryContainer, size: 24),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  item['label'],
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: scheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return GestureDetector(
                    onTap: () => setState(() => _selectedIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 60,
                      height: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(item['icon'], color: scheme.onSurfaceVariant, size: 24),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WaveArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFFFD600)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.2, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.15, size.height * 0.45, size.width * 0.4, size.height * 0.55)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.65, size.width * 0.55, size.height * 0.3)
      ..lineTo(size.width * 0.8, size.height * 0.2)
      ..moveTo(size.width * 0.65, size.height * 0.12)
      ..lineTo(size.width * 0.82, size.height * 0.19)
      ..lineTo(size.width * 0.75, size.height * 0.36);

    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
