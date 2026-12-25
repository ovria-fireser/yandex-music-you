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

  final List<Map<String, String>> _moods = [
    {'title': 'Моя волна', 'sub': 'Бесконечный поток под твой вкус'},
    {'title': 'Бодрый поток', 'sub': 'Энергичные треки для движения'},
    {'title': 'Ночной вайб', 'sub': 'Атмосферный звук для вечера'},
    {'title': 'Любимое', 'sub': 'Твои главные треки вперемешку'},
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
    final mood = _moods[_moodIndex];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.auto_awesome, size: 20, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 10),
            Text('YandexMusic You', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.search_rounded)),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Center(
              child: SizedBox(
                width: 310,
                height: 310,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, __) => Transform.scale(
                        scale: _isPlaying ? 1.0 + (_pulseCtrl.value * 0.14) : 0.96,
                        child: Container(
                          width: 265,
                          height: 265,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFA820FF).withOpacity(_isPlaying ? 0.45 : 0.2),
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
                            width: 235,
                            height: 235,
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
                      width: 235,
                      height: 235,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [Colors.black.withOpacity(0.15), Colors.black.withOpacity(0.45)]),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(mood['title']!, style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 36),
                          child: Text(mood['sub']!, textAlign: TextAlign.center, maxLines: 2, style: textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.85))),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => setState(() => _isPlaying = !_isPlaying),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD600),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 26),
                          label: Text(_isPlaying ? 'Пауза' : 'Слушать', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            FilledButton.tonal(
              onPressed: _shakeWave,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(size: const Size(26, 22), painter: WaveArrowPainter(color: scheme.primary)),
                  const SizedBox(width: 12),
                  Text('Встряхнуть Мою волну', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSecondaryContainer)),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Главная'),
          NavigationDestination(icon: Icon(Icons.music_note_outlined), selectedIcon: Icon(Icons.music_note), label: 'Музыка'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Книги'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Коллекция'),
        ],
      ),
    );
  }
}

class WaveArrowPainter extends CustomPainter {
  final Color color;
  WaveArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.15, size.height * 0.45, size.width * 0.42, size.height * 0.55)
      ..quadraticBezierTo(size.width * 0.62, size.height * 0.65, size.width * 0.58, size.height * 0.3)
      ..lineTo(size.width * 0.85, size.height * 0.2)
      ..moveTo(size.width * 0.68, size.height * 0.1)
      ..lineTo(size.width * 0.86, size.height * 0.19)
      ..lineTo(size.width * 0.78, size.height * 0.38);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
