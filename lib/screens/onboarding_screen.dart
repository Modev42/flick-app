import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_colors.dart';
import 'auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _iconAnim;

  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.explore_rounded,
      'gradient': [Color(0xFF7C5CFC), Color(0xFF5A3DD4)],
      'title': 'Görevleri Keşfet',
      'subtitle': 'Binlerce eğlenceli görev seni bekliyor.\nKomedi, spor, müzik ve çok daha fazlası.',
    },
    {
      'icon': Icons.send_rounded,
      'gradient': [Color(0xFFFF3B5C), Color(0xFFCC2244)],
      'title': 'Arkadaşına Gönder',
      'subtitle': 'İstediğin görevi seç, arkadaşına gönder.\nBakalım kim daha iyi yapacak?',
    },
    {
      'icon': Icons.videocam_rounded,
      'gradient': [Color(0xFF00C2FF), Color(0xFF0090CC)],
      'title': 'Videoyla Paylaş',
      'subtitle': 'Görevi tamamla, videoyu yükle,\ntopluluğunla paylaş ve öne çık!',
    },
    {
      'icon': Icons.emoji_events_rounded,
      'gradient': [Color(0xFFFFD700), Color(0xFFFF9500)],
      'title': 'Liderliğe Yüksel',
      'subtitle': 'Puan kazan, rozet topla,\nliderlik tablosunda yerine al.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _iconAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _iconAnim.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const LoginScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    final gradientColors = (page['gradient'] as List<Color>);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              gradientColors[0].withOpacity(0.15),
              AppColors.background,
              AppColors.background,
            ],
            stops: const [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo
                    Row(
                      children: [
                        Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(colors: gradientColors),
                          ),
                          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 8),
                        const Text('flick', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                      ],
                    ),
                    GestureDetector(
                      onTap: _finish,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: AppColors.card,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text('Atla', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),

              // Sayfalar
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) {
                    setState(() => _currentPage = i);
                    _iconAnim.reset();
                    _iconAnim.forward();
                  },
                  itemCount: _pages.length,
                  itemBuilder: (ctx, i) => _buildPage(_pages[i]),
                ),
              ),

              // Alt kısım
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                child: Column(
                  children: [
                    // Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (i) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: _currentPage == i
                                ? LinearGradient(colors: gradientColors)
                                : null,
                            color: _currentPage == i ? null : AppColors.card2,
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 28),

                    // Devam butonu
                    GestureDetector(
                      onTap: _next,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 17),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(colors: gradientColors),
                          boxShadow: [
                            BoxShadow(
                              color: gradientColors[0].withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _currentPage == _pages.length - 1 ? '🚀  Hadi Başlayalım!' : 'Devam Et →',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Giriş linki
                    GestureDetector(
                      onTap: _finish,
                      child: const Text(
                        'Zaten hesabım var →',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> page) {
    final gradientColors = (page['gradient'] as List<Color>);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Glowing icon container
          ScaleTransition(
            scale: CurvedAnimation(parent: _iconAnim, curve: Curves.easeOutBack),
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [gradientColors[0].withOpacity(0.2), gradientColors[1].withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: gradientColors[0].withOpacity(0.4), width: 1.5),
                boxShadow: [
                  BoxShadow(color: gradientColors[0].withOpacity(0.25), blurRadius: 40, spreadRadius: 5),
                ],
              ),
              child: Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [BoxShadow(color: gradientColors[0].withOpacity(0.4), blurRadius: 20)],
                  ),
                  child: Icon(page['icon'] as IconData, color: Colors.white, size: 44),
                ),
              ),
            ),
          ),

          const SizedBox(height: 52),

          FadeTransition(
            opacity: _iconAnim,
            child: Text(
              page['title'],
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1.15,
                letterSpacing: -0.5,
              ),
            ),
          ),

          const SizedBox(height: 16),

          FadeTransition(
            opacity: _iconAnim,
            child: Text(
              page['subtitle'],
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.55),
                fontSize: 16,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}