import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/storage/secure_storage_service.dart';
import 'data/auth_repository.dart';
import 'models/auth_models.dart';
import 'theme/auth_theme.dart';

/// Odoo-inspired Login Screen connected to `/api/sales/login`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.authService,
    this.onLoginSuccess,
    this.initialServerUrl = ApiEndpoints.defaultBaseUrl,
    this.initialDatabase = ApiEndpoints.defaultDatabase,
    this.initialErrorMessage,
  });

  final AuthService? authService;
  final ValueChanged<AuthSession>? onLoginSuccess;
  final String initialServerUrl;
  final String initialDatabase;
  final String? initialErrorMessage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final AuthService _authService;
  late final TextEditingController _serverUrlController;
  late final TextEditingController _databaseController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService =
        widget.authService ??
        AuthRepository(
          apiClient: ApiClient(),
          storageService: SecureStorageService(),
        );
    _serverUrlController = TextEditingController(text: widget.initialServerUrl);
    _databaseController = TextEditingController(text: widget.initialDatabase);
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _errorMessage = widget.initialErrorMessage;
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialServerUrl != widget.initialServerUrl &&
        widget.initialServerUrl.isNotEmpty) {
      _serverUrlController.text = widget.initialServerUrl;
    }
    if (oldWidget.initialDatabase != widget.initialDatabase &&
        widget.initialDatabase.isNotEmpty) {
      _databaseController.text = widget.initialDatabase;
    }
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    _databaseController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateServerUrl(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Server URL is required';
    }
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return 'Enter a valid URL starting with http:// or https://';
    }
    if (uri.host.isEmpty || uri.host.contains(' ')) {
      return 'Enter a valid server host name (e.g. https://your-server.com)';
    }
    final bool isLocalhost = uri.host.toLowerCase() == 'localhost';
    final bool hasDomainOrIp = uri.host.contains('.');
    if (!isLocalhost && !hasDomainOrIp) {
      return 'Enter a valid server domain or IP address';
    }
    return null;
  }

  String? _validateRequired(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel is required';
    }
    return null;
  }

  Future<void> _submitLogin() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final AuthSession session = await _authService.login(
        AuthCredentials(
          serverUrl: _serverUrlController.text.trim(),
          database: _databaseController.text.trim(),
          username: _usernameController.text.trim(),
          password: _passwordController.text,
        ),
      );

      if (!mounted) {
        return;
      }

      if (widget.onLoginSuccess != null) {
        widget.onLoginSuccess!(session);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Signed in as ${session.displayName} (${session.database})',
            ),
            backgroundColor: const Color.fromRGBO(198, 138, 77, 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Unable to sign in. Please verify your server URL, database, and credentials.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> databases = _authService.availableDatabases;
    final Size screenSize = MediaQuery.sizeOf(context);
    final bool isWide = screenSize.width >= 600;
    final double topGap = (screenSize.height * (isWide ? 0.32 : 0.27))
        .clamp(150.0, 340.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF3EB),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Aura-Living-Room-Elegance.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 24 : 3,
                  0,
                  isWide ? 24 : 3,
                  isWide ? 24 : 0,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: topGap),
                      PhysicalShape(
                        clipper: _WavyTopCardClipper(),
                        color: const Color.fromARGB(194, 233, 231, 230),
                        elevation: 8,
                        shadowColor: const Color(0x26000000),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 20, 12, 24),
                          child: PhysicalShape(
                            clipper: _WavyTopCardClipper(),
                            color: AuthTheme.cardWhite.withValues(alpha: 0.98),
                            elevation: 8,
                            shadowColor: const Color(0x26000000),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                40,
                                22,
                                24,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const Text(
                                      'Sign in',
                                      style: TextStyle(
                                        color: AuthTheme.textDark,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    if (_errorMessage != null) ...[
                                      _AuthErrorBanner(
                                        message: _errorMessage!,
                                        onDismiss: () {
                                          setState(() {
                                            _errorMessage = null;
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    TextFormField(
                                      key: const Key('login_server_url_field'),
                                      controller: _serverUrlController,
                                      enabled: !_isLoading,
                                      keyboardType: TextInputType.url,
                                      textInputAction: TextInputAction.next,
                                      style: const TextStyle(
                                        color: AuthTheme.textDark,
                                        fontSize: 15,
                                      ),
                                      decoration: AuthTheme.inputDecoration(
                                        labelText: 'Server URL',
                                        hintText: ApiEndpoints.defaultBaseUrl,
                                        prefixIcon: Icons.dns_outlined,
                                      ),
                                      validator: _validateServerUrl,
                                    ),
                                    const SizedBox(height: 14),
                                    TextFormField(
                                      key: const Key('login_database_field'),
                                      controller: _databaseController,
                                      enabled: !_isLoading,
                                      textInputAction: TextInputAction.next,
                                      style: const TextStyle(
                                        color: AuthTheme.textDark,
                                        fontSize: 15,
                                      ),
                                      decoration: AuthTheme.inputDecoration(
                                        labelText: 'Database',
                                        hintText: ApiEndpoints.defaultDatabase,
                                        prefixIcon: Icons.storage_outlined,
                                        suffixIcon: databases.isNotEmpty
                                            ? PopupMenuButton<String>(
                                                key: const Key(
                                                  'login_database_picker_button',
                                                ),
                                                enabled: !_isLoading,
                                                tooltip: 'Select database',
                                                icon: const Icon(
                                                  Icons.arrow_drop_down_rounded,
                                                  color: AuthTheme.textMuted,
                                                ),
                                                color: AuthTheme.cardWhite,
                                                onSelected: (String selected) {
                                                  setState(() {
                                                    _databaseController.text =
                                                        selected;
                                                    _errorMessage = null;
                                                  });
                                                },
                                                itemBuilder: (BuildContext context) {
                                                  return databases
                                                      .map(
                                                        (
                                                          String db,
                                                        ) => PopupMenuItem<String>(
                                                          value: db,
                                                          child: Text(
                                                            db,
                                                            style:
                                                                const TextStyle(
                                                                  color: AuthTheme
                                                                      .textDark,
                                                                  fontSize: 14,
                                                                ),
                                                          ),
                                                        ),
                                                      )
                                                      .toList();
                                                },
                                              )
                                            : null,
                                      ),
                                      validator: (String? value) =>
                                          _validateRequired(value, 'Database'),
                                    ),
                                    const SizedBox(height: 14),
                                    TextFormField(
                                      key: const Key('login_username_field'),
                                      controller: _usernameController,
                                      enabled: !_isLoading,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      style: const TextStyle(
                                        color: AuthTheme.textDark,
                                        fontSize: 15,
                                      ),
                                      decoration: AuthTheme.inputDecoration(
                                        labelText: 'Username',
                                        hintText: 'Enter username or email',
                                        prefixIcon: Icons.person_outline,
                                      ),
                                      validator: (String? value) =>
                                          _validateRequired(value, 'Username'),
                                    ),
                                    const SizedBox(height: 14),
                                    TextFormField(
                                      key: const Key('login_password_field'),
                                      controller: _passwordController,
                                      enabled: !_isLoading,
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submitLogin(),
                                      style: const TextStyle(
                                        color: AuthTheme.textDark,
                                        fontSize: 15,
                                      ),
                                      decoration: AuthTheme.inputDecoration(
                                        labelText: 'Password',
                                        hintText: 'Enter your password',
                                        prefixIcon: Icons.lock_outline,
                                        suffixIcon: IconButton(
                                          key: const Key(
                                            'login_password_toggle',
                                          ),
                                          tooltip: _obscurePassword
                                              ? 'Show password'
                                              : 'Hide password',
                                          onPressed: _isLoading
                                              ? null
                                              : () {
                                                  setState(() {
                                                    _obscurePassword =
                                                        !_obscurePassword;
                                                  });
                                                },
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: AuthTheme.textMuted,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      validator: (String? value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Password is required';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 22),
                                    SizedBox(
                                      height: 48,
                                      child: FilledButton(
                                        key: const Key('login_submit_button'),
                                        onPressed: _isLoading
                                            ? null
                                            : _submitLogin,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFC68A4D,
                                          ),
                                          foregroundColor: AuthTheme.cardWhite,
                                          disabledBackgroundColor: AuthTheme
                                              .primaryTeal
                                              .withValues(alpha: 0.65),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              AuthTheme.buttonRadius,
                                            ),
                                          ),
                                        ),
                                        child: _isLoading
                                            ? const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2.2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(
                                                            AuthTheme.cardWhite,
                                                          ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 10),
                                                  Text(
                                                    'Signing in...',
                                                    style: TextStyle(
                                                      color:
                                                          AuthTheme.cardWhite,
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : const Text(
                                                'Log In',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WavyTopCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double radius = 24.0;
    final Path path = Path()
      ..moveTo(0, 60)
      ..quadraticBezierTo(0, 5, 60, 4)
      // More pronounced smooth wave
      ..cubicTo(
        size.width * 0.25,
        0,
        size.width * 0.65,
        55,
        size.width - radius,
        42,
      )
      ..quadraticBezierTo(size.width, 42, size.width, 42 + radius)
      ..lineTo(size.width, size.height - radius)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - radius,
        size.height,
      )
      ..lineTo(radius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - radius)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('login_error_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AuthTheme.errorSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AuthTheme.errorRed.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline,
              color: AuthTheme.errorRed,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AuthTheme.errorRed,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close, color: AuthTheme.errorRed, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}
