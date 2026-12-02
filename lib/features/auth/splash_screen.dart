import 'package:material_ui/material_ui.dart';

import '../../core/navigation/main_shell.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage_service.dart';
import 'data/auth_repository.dart';
import 'login_screen.dart';
import 'models/auth_models.dart';
import 'widgets/auth_branding_header.dart';

/// Startup splash screen with corner watermark accents and animated progress bar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Color _backgroundColor = Color(0xFFFAF9F7);
  static const Color _taglineColor = Color(0xFF475569);
  static const Color _gold = Color(0xFFC68B59);
  static const Color _trackColor = Color(0xFFF3EAE0);
  static const Duration _splashDuration = Duration(seconds: 5);

  late final AuthService _authService;
  late final AnimationController _entranceController;
  late final AnimationController _progressController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ??
        AuthRepository(
          apiClient: ApiClient(),
          storageService: SecureStorageService(),
        );

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutBack),
    );
    _entranceController.forward();

    _progressController = AnimationController(
      vsync: this,
      duration: _splashDuration,
    )..forward();

    _bootstrap();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    AuthSession? session;
    try {
      final results = await Future.wait<dynamic>([
        Future<void>.delayed(_splashDuration),
        _authService.restoreValidatedSession(),
      ]);
      session = results[1] as AuthSession?;
    } catch (_) {
      session = null;
    }

    if (!mounted) return;

    if (session != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const MainShell(),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (routeContext) => LoginScreen(
            onLoginSuccess: (_) {
              Navigator.of(routeContext).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const MainShell(),
                ),
              );
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Stack(
        children: [
          Positioned(
            top: -55,
            left: -55,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.06,
                child: Image.asset(
                  auraLuxeLogoAsset,
                  width: 220,
                  height: 220,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -65,
            right: -55,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.06,
                child: Image.asset(
                  auraLuxeLogoAsset,
                  width: 240,
                  height: 240,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          auraLuxeLogoAsset,
                          width: 128,
                          height: 128,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'STYLE YOUR HOME WITH AURA',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2.8,
                            color: _taglineColor,
                          ),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: 116,
                          height: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, _) {
                                return LinearProgressIndicator(
                                  value: _progressController.value,
                                  backgroundColor: _trackColor,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    _gold,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
