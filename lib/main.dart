import 'package:flutter/material.dart';

void main() {
  runApp(const YandexMusicYouApp());
}

class YandexMusicYouApp extends StatelessWidget {
  const YandexMusicYouApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YandexMusic You',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA820FF),
          brightness: Brightness.dark,
          primary: const Color(0xFFFFD600),
          onPrimary: Colors.black,
          secondaryContainer: const Color(0xFFFFD600),
          onSecondaryContainer: Colors.black,
        ),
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

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isPlaying = false;
  late AnimationController _pulseController;

  final List<String> _waveMoods = [
    'Моя волна',
    'Бодрый поток',
    'Ночной вайб',
    'Любимое',
  ];
  int _currentMoodIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _shakeWave() {
    setState(() {
      _currentMoodIndex = (_currentMoodIndex + 1) % _waveMoods.length;
      _isPlaying = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 1),
            Center(
              child: SizedBox(
                width: 300,
                height: 310,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = _isPlaying
                            ? 1.0 + (_pulseController.value * 0.08)
                            : 1.0;
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 260,
                            height: 260,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [
                                  Color(0xFFD59BFF),
                                  Color(0xFFA820FF),
                                  Color(0xFF6A0DAD),
                                ],
                                stops: [0.3, 0.75, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFA820FF).withOpacity(_isPlaying ? 0.5 : 0.25),
                                  blurRadius: _isPlaying ? 45 : 25,
                                  spreadRadius: _isPlaying ? 10 : 2,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      top: 95,
                      child: Text(
                        _waveMoods[_currentMoodIndex],
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: FloatingActionButton(
                          onPressed: () {
                            setState(() {
                              _isPlaying = !_isPlaying;
                            });
                          },
                          backgroundColor: const Color(0xFFFFD600),
                          foregroundColor: Colors.black,
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            size: 42,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(flex: 1),
            Center(
              child: InkWell(
                onTap: _shakeWave,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomPaint(
                        size: const Size(48, 36),
                        painter: WaveArrowPainter(),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Встряхнуть\nМою волну',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFD600),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: const Color(0xFF121212),
        indicatorColor: const Color(0xFFFFD600),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.auto_awesome, color: Colors.black),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.music_note, color: Colors.black),
            label: 'Музыка',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.menu_book, color: Colors.black),
            label: 'Книги',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline, color: Colors.white70),
            selectedIcon: Icon(Icons.favorite, color: Colors.black),
            label: 'Коллекция',
          ),
        ],
      ),
    );
  }
}

class WaveArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD600)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.85);
    path.quadraticBezierTo(size.width * 0.15, size.height * 0.45, size.width * 0.4, size.height * 0.55);
    path.quadraticBezierTo(size.width * 0.6, size.height * 0.65, size.width * 0.55, size.height * 0.3);
    path.lineTo(size.width * 0.8, size.height * 0.2);

    path.moveTo(size.width * 0.65, size.height * 0.12);
    path.lineTo(size.width * 0.82, size.height * 0.19);
    path.lineTo(size.width * 0.75, size.height * 0.36);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
