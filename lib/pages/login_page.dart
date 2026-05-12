import 'package:biometric_auth/services/biometric_exception.dart';
import 'package:biometric_auth/services/biometric_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/material.dart';

// Enum internal untuk mode tampilan
enum _AuthMethod { face, fingerprint, password }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  _AuthMethod? _activeMethod;

  bool _isLoading = false;

  String? _errorMessage;

  BiometricErrorCode? _errorCode;

  List<_AuthMethod> _availableMethods = [];

  final BiometricService _service = BiometricService();

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    // Animasi 'berdenyut' saat menunggu respons biometrik
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _init();
  }

  Future<void> _init() async {
    final available = await _service.isBiometricAvailable();
    final types = await _service.getAvailableBiometrics();

    // Tentukan metode yang tersedia berdasarkan BiometricType
    // Android face  → BiometricType.weak
    // iOS Face ID   → BiometricType.face
    // Fingerprint   → BiometricType.fingerprint atau BiometricType.strong
    final hasFace =
        types.contains(BiometricType.face) ||
        types.contains(BiometricType.weak);
    final hasFingerprint =
        types.contains(BiometricType.fingerprint) ||
        types.contains(BiometricType.strong);

    // Password selalu tersedia
    setState(() {
      _availableMethods = [];

      if (hasFace) {
        _availableMethods.add(_AuthMethod.face);
      }

      if (hasFingerprint) {
        _availableMethods.add(_AuthMethod.fingerprint);
      }

      _availableMethods.add(_AuthMethod.password);
    });
  }

  void _handleError(BiometricException e) {
    setState(() {
      _errorMessage = e.userMessage;
      _errorCode = e.code;

      if (e.requiresFallback) {
        _activeMethod = _AuthMethod.password;
      }
    });
  }

  Future<void> _loginWithBiometric() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.authenticate();

      if (result) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Login berhasil')));
      }
    } on BiometricException catch (e) {
      _handleError(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Digunakan di widget:
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biometric Auth')),

      body: Center(
        child: ScaleTransition(
          scale: _isLoading ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
          child: GestureDetector(
            onTap: _loginWithBiometric,
            child: const Icon(Icons.fingerprint, size: 80),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
}
