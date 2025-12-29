library fasocar_app;

import 'dart:async';
import 'dart:ui';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Ces fichiers font partie de la même librairie.
part 'home_screens.dart';
part 'profile_screen.dart';
part 'models.dart';
part 'wallet_messages.dart';
part 'home_and_rides.dart';
part 'api_client.dart';

/// Modes de l'app : un seul APK, deux modes d'utilisation.
enum AppMode { passenger, driver }

/// Onglets principaux (bottom navigation).
enum MainTab { home, wallet, messages, profile }

/// Cycle d'une course (flow de base).
enum RidePhase {
  idle, // aucune course
  searching, // on cherche un chauffeur
  driverAssigned, // chauffeur trouvé
  onTrip, // course en cours
  finished, // course terminée (résumé)
}

/// Types de trajets (en ville, inter-ville, covoiturage).
enum RideCategory { city, intercity, carpool }

/// Clés supplémentaires pour l'authentification & la dernière session.
const String _kFasoCarPasswordKey = 'fasocar_password';
const String _kFasoCarHasAccountKey = 'fasocar_has_account';
const String _kFasoCarLastModeKey = 'fasocar_last_mode';
const String _kFasoCarAccessTokenKey = 'fasocar_access_token';

class FasoCarApp extends StatefulWidget {
  const FasoCarApp({super.key});

  @override
  State<FasoCarApp> createState() => _FasoCarAppState();
}

class _FasoCarAppState extends State<FasoCarApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  void _handleAuthenticated(String name, AppMode mode) {
    final displayName = name.trim().isEmpty ? 'Utilisateur' : name.trim();

    _navigatorKey.currentState?.pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) {
          return FasoCarShell(
            key: const ValueKey('app-shell'),
            userName: displayName,
            initialMode: mode,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasoCar',
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: ThemeMode.system,
      navigatorKey: _navigatorKey,
      home: AuthFlow(
        key: const ValueKey('auth-flow'),
        onAuthenticated: _handleAuthenticated,
      ),
    );
  }
}

/// ---------- THEMES ----------

ThemeData _buildLightTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF00897B),
      brightness: Brightness.light,
    ),
  );

  final cs = base.colorScheme;

  return base.copyWith(
    scaffoldBackgroundColor: cs.background,
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: cs.surface,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: cs.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: cs.primary.withOpacity(0.12),
      labelTextStyle: MaterialStateProperty.all(
        GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}

ThemeData _buildDarkTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF00897B),
      brightness: Brightness.dark,
    ),
  );

  final cs = base.colorScheme;

  return base.copyWith(
    scaffoldBackgroundColor: cs.background,
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: cs.surface,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: cs.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: cs.primary.withOpacity(0.25),
      labelTextStyle: MaterialStateProperty.all(
        GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}

/// ---------- FLOW D’AUTH (Onboarding + Inscription + Connexion) ----------

enum _AuthStage { welcome, modeChoice, signUp, login }

class AuthFlow extends StatefulWidget {
  final void Function(String userName, AppMode mode) onAuthenticated;

  const AuthFlow({super.key, required this.onAuthenticated});

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  _AuthStage _stage = _AuthStage.welcome;
  bool _checkingExisting = true;
  bool _hasExistingAccount = false;

  AppMode? _selectedMode;

  // API client branché sur le backend NestJS
  final FasoCarApi _api = FasoCarApi();

  // Pour éviter les double-clics
  bool _isSubmitting = false;

  // Champs pour l’inscription / connexion.
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController(text: '+226');
  final _passwordController = TextEditingController();

  bool _showSignupPassword = false;
  bool _showLoginPassword = false;

  final GlobalKey<FormState> _signupFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _checkExistingAccount();
  }

  Future<void> _checkExistingAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAccount = prefs.getBool(_kFasoCarHasAccountKey) ?? false;

    setState(() {
      _hasExistingAccount = hasAccount;
      _stage = hasAccount ? _AuthStage.login : _AuthStage.welcome;
      _checkingExisting = false;
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _api.close();
    super.dispose();
  }

  void _goToModeChoice() {
    setState(() {
      _stage = _AuthStage.modeChoice;
    });
  }

  void _goToSignUp() {
    setState(() {
      _stage = _AuthStage.signUp;
    });
  }

  void _goToLogin() {
    setState(() {
      _stage = _AuthStage.login;
    });
  }

  String _buildDisplayName(String first, String last) {
    final f = first.trim();
    final l = last.trim();
    if (f.isEmpty && l.isEmpty) return 'Utilisateur';
    if (f.isEmpty) return l;
    if (l.isEmpty) return f;
    return '$f $l';
  }

  Future<void> _submitSignUp() async {
    if (_isSubmitting) return;

    if (_selectedMode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choisis d’abord ton rôle (passager ou chauffeur).'),
        ),
      );
      return;
    }

    final form = _signupFormKey.currentState;
    if (form == null) return;
    if (!form.validate()) {
      return;
    }

    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final ageStr = _ageController.text.trim();
    final password = _passwordController.text;

    final age = int.tryParse(ageStr);
    if (age == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Âge invalide.')),
      );
      return;
    }

    final mode = _selectedMode ?? AppMode.passenger;

    setState(() => _isSubmitting = true);

    try {
      // 1️⃣ Création côté backend NestJS
      await _api.registerUser(
        firstName: first,
        lastName: last,
        email: email,
        phone: phone,
        age: age,
        password: password,
        mode: mode,
      );

      // 2️⃣ Sauvegarde locale pour l’app (profil / dernière session)
      final prefs = await SharedPreferences.getInstance();

      // Ces clés viennent de profile_screen.dart
      await prefs.setString(_kFasoCarFirstNameKey, first);
      await prefs.setString(_kFasoCarLastNameKey, last);
      await prefs.setString(_kFasoCarEmailKey, email);
      await prefs.setString(_kFasoCarPhoneKey, phone);
      await prefs.setInt(_kFasoCarAgeKey, age);
      await prefs.setString(_kFasoCarPasswordKey, password);
      await prefs.setBool(_kFasoCarHasAccountKey, true);

      await prefs.setString(
        _kFasoCarLastModeKey,
        mode == AppMode.passenger ? 'passenger' : 'driver',
      );

      final displayName = _buildDisplayName(first, last);
      widget.onAuthenticated(displayName, mode);
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message.isNotEmpty
                ? e.message
                : 'Erreur serveur, réessaie plus tard.',
          ),
        ),
      );
    } catch (e) {
      // Erreur réseau ou CORS
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Erreur de connexion. Vérifie ta connexion internet et que le serveur FasoCar est démarré.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _submitLogin() async {
    if (_isSubmitting) return;

    final form = _loginFormKey.currentState;
    if (form == null) return;
    if (!form.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() => _isSubmitting = true);

    try {
      // 1️⃣ Vérification côté backend (AuthController /auth/login)
      final result = await _api.login(email: email, password: password);

      final prefs = await SharedPreferences.getInstance();

      // On enregistre le token JWT pour les futurs appels
      await prefs.setString(_kFasoCarAccessTokenKey, result.accessToken);
      await prefs.setString(_kFasoCarEmailKey, email);

      // Si le backend renvoie un objet user, on met à jour le profil local
      final backendUser = result.user;
      if (backendUser.isNotEmpty) {
        final first = (backendUser['firstName'] ?? '') as String;
        final last = (backendUser['lastName'] ?? '') as String;
        final phone = (backendUser['phone'] ?? '') as String;
        final age = backendUser['age'];

        if (first.isNotEmpty) {
          await prefs.setString(_kFasoCarFirstNameKey, first);
        }
        if (last.isNotEmpty) {
          await prefs.setString(_kFasoCarLastNameKey, last);
        }
        if (phone.isNotEmpty) {
          await prefs.setString(_kFasoCarPhoneKey, phone);
        }
        if (age is int) {
          await prefs.setInt(_kFasoCarAgeKey, age);
        }
      }

      final first = prefs.getString(_kFasoCarFirstNameKey) ?? '';
      final last = prefs.getString(_kFasoCarLastNameKey) ?? '';
      final displayName = _buildDisplayName(first, last);

      final lastModeRaw = prefs.getString(_kFasoCarLastModeKey);
      AppMode mode;
      if (lastModeRaw == 'driver') {
        mode = AppMode.driver;
      } else {
        mode = AppMode.passenger;
      }

      widget.onAuthenticated(displayName, mode);
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message.isNotEmpty
                ? e.message
                : 'Identifiants invalides ou erreur serveur.',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Erreur de connexion. Vérifie ta connexion internet et que le serveur FasoCar est démarré.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_checkingExisting) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: cs.primary,
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              cs.primary.withOpacity(0.12),
              cs.secondaryContainer.withOpacity(0.22),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _buildStage(),
          ),
        ),
      ),
    );
  }

  Widget _buildStage() {
    switch (_stage) {
      case _AuthStage.welcome:
        return _buildWelcome();
      case _AuthStage.modeChoice:
        return _buildModeChoice();
      case _AuthStage.signUp:
        return _buildSignUpForm();
      case _AuthStage.login:
        return _buildLoginForm();
    }
  }

  Widget _buildWelcome() {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('welcome'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Hero(
                tag: 'app-logo',
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.local_taxi_rounded,
                    size: 24,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Hero(
                tag: 'app-title',
                child: Text(
                  'FasoCar',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Une app de transport\nmoderne pour le Burkina.',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Courses en ville, inter-villes, covoiturage et sécurité pensée pour Ouaga, Bobo et toutes les grandes villes.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: cs.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          const _OnboardingBullet(
            icon: Icons.security_rounded,
            title: 'Compte obligatoire',
            subtitle:
                'Toutes les infos de base sont requises pour protéger passagers et chauffeurs.',
          ),
          const SizedBox(height: 12),
          const _OnboardingBullet(
            icon: Icons.map_rounded,
            title: 'Trajets optimisés',
            subtitle: 'Itinéraires adaptés au contexte local.',
          ),
          const Spacer(),
          if (_hasExistingAccount) ...[
            Text(
              'Tu as déjà un compte FasoCar sur cet appareil. Connecte-toi directement.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _goToLogin,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Se connecter',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: _isSubmitting ? null : _goToModeChoice,
                child: const Text(
                  'Créer un nouveau compte',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ] else ...[
            Text(
              'En 2 étapes : choix du rôle (passager/chauffeur), puis création d’un profil complet.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _goToModeChoice,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Commencer',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: _isSubmitting ? null : _goToLogin,
                child: const Text(
                  'J’ai déjà un compte',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModeChoice() {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      key: const ValueKey('modeChoice'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed:
                _isSubmitting ? null : () => setState(() => _stage = _AuthStage.welcome),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(height: 4),
          Text(
            'Choisis comment tu veux utiliser FasoCar',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ton choix permet d’ouvrir directement la bonne interface (passager ou chauffeur partenaire).',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          _ModeChoiceCard(
            title: 'Je suis passager',
            description:
                'Je veux commander des courses, faire du covoiturage, suivre mes trajets et payer facilement.',
            icon: Icons.person_rounded,
            selected: _selectedMode == AppMode.passenger,
            onTap: _isSubmitting
                ? () {}
                : () {
                    setState(() {
                      _selectedMode = AppMode.passenger;
                    });
                  },
          ),
          const SizedBox(height: 12),
          _ModeChoiceCard(
            title: 'Je suis chauffeur',
            description:
                'Je veux recevoir des demandes de courses, voir mes revenus, mon historique et mes statistiques.',
            icon: Icons.directions_car_filled_rounded,
            selected: _selectedMode == AppMode.driver,
            onTap: _isSubmitting
                ? () {}
                : () {
                    setState(() {
                      _selectedMode = AppMode.driver;
                    });
                  },
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedMode == null || _isSubmitting
                  ? null
                  : _goToSignUp,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Créer mon compte',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _isSubmitting ? null : _goToLogin,
              child: const Text(
                'J’ai déjà un compte',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm() {
    final cs = Theme.of(context).colorScheme;
    final mode = _selectedMode ?? AppMode.passenger;
    final modeLabel =
        mode == AppMode.passenger ? 'passager' : 'chauffeur partenaire';

    return SingleChildScrollView(
      key: const ValueKey('signupForm'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed:
                _isSubmitting ? null : () => setState(() => _stage = _AuthStage.modeChoice),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(height: 4),
          Text(
            'Création du profil $modeLabel',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Toutes les informations ci-dessous sont obligatoires pour créer un compte sécurisé.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: cs.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface.withOpacity(0.98),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _signupFormKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _firstNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: 'Prénom',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Prénom obligatoire';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _lastNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: 'Nom',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nom obligatoire';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Adresse e-mail',
                      hintText: 'exemple@domaine.com',
                      prefixIcon: const Icon(Icons.email_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) {
                        return 'E-mail obligatoire';
                      }
                      if (!v.contains('@') || !v.contains('.')) {
                        return 'E-mail invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Âge',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (value) {
                            final v = value?.trim() ?? '';
                            if (v.isEmpty) {
                              return 'Obligatoire';
                            }
                            final parsed = int.tryParse(v);
                            if (parsed == null || parsed <= 0) {
                              return 'Âge invalide';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Numéro de téléphone',
                            hintText: '+226 70 00 00 00',
                            prefixIcon:
                                const Icon(Icons.phone_iphone_rounded),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (value) {
                            final v = value?.trim() ?? '';
                            if (v.isEmpty) {
                              return 'Téléphone obligatoire';
                            }
                            if (v.length < 8) {
                              return 'Numéro trop court';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: !_showSignupPassword,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      hintText: 'Au moins 6 caractères',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showSignupPassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                        ),
                        onPressed: () {
                          setState(() {
                            _showSignupPassword = !_showSignupPassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      final v = value ?? '';
                      if (v.isEmpty) {
                        return 'Mot de passe obligatoire';
                      }
                      if (v.length < 6) {
                        return 'Minimum 6 caractères';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Dans une vraie version, le mot de passe serait stocké de façon sécurisée côté serveur (hashé). Ici, c’est un mock local + backend Nest en dev.',
                      style: TextStyle(
                        fontSize: 10,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitSignUp,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Créer mon compte et continuer',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _isSubmitting ? null : _goToLogin,
              child: const Text(
                'J’ai déjà un compte',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      key: const ValueKey('loginForm'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_hasExistingAccount)
            IconButton(
              onPressed:
                  _isSubmitting ? null : () => setState(() => _stage = _AuthStage.welcome),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          if (_hasExistingAccount)
            const SizedBox(height: 4)
          else
            const SizedBox(height: 8),
          Text(
            'Connexion à ton compte',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Entre ton e-mail et ton mot de passe pour continuer sur FasoCar.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface.withOpacity(0.98),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _loginFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Adresse e-mail',
                      prefixIcon: const Icon(Icons.email_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) {
                        return 'E-mail obligatoire';
                      }
                      if (!v.contains('@') || !v.contains('.')) {
                        return 'E-mail invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: !_showLoginPassword,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showLoginPassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                        ),
                        onPressed: () {
                          setState(() {
                            _showLoginPassword = !_showLoginPassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      final v = value ?? '';
                      if (v.isEmpty) {
                        return 'Mot de passe obligatoire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Fonction "mot de passe oublié" à connecter plus tard.',
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Mot de passe oublié ?',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitLogin,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Se connecter',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      _firstNameController.clear();
                      _lastNameController.clear();
                      _ageController.clear();
                      _phoneController.text = '+226';
                      setState(() {
                        _stage = _AuthStage.modeChoice;
                      });
                    },
              child: const Text(
                'Créer un nouveau compte',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte de choix de mode (passager / chauffeur)
class _ModeChoiceCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChoiceCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_ModeChoiceCard> createState() => _ModeChoiceCardState();
}

class _ModeChoiceCardState extends State<_ModeChoiceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (value) {
          setState(() => _pressed = value);
        },
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.selected
                ? cs.primaryContainer.withOpacity(0.95)
                : cs.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.selected
                  ? cs.primary
                  : cs.outlineVariant.withOpacity(0.5),
              width: widget.selected ? 1.6 : 1,
            ),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: cs.primary.withOpacity(0.35),
                      blurRadius: 24,
                      spreadRadius: 1.0,
                      offset: const Offset(0, 10),
                    )
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.selected
                      ? cs.onPrimaryContainer.withOpacity(0.12)
                      : cs.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  widget.icon,
                  color:
                      widget.selected ? cs.onPrimaryContainer : cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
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
}

/// Petit bullet text + icône sur l’onboarding
class _OnboardingBullet extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _OnboardingBullet({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: cs.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ---------- SHELL PRINCIPAL (mode + bottom bar + ridePhase) ----------

class FasoCarShell extends StatefulWidget {
  final String userName;
  final AppMode initialMode;

  const FasoCarShell({
    super.key,
    required this.userName,
    required this.initialMode,
  });

  @override
  State<FasoCarShell> createState() => _FasoCarShellState();
}

class _FasoCarShellState extends State<FasoCarShell> {
  late AppMode _mode;
  MainTab _tab = MainTab.home;
  RidePhase _ridePhase = RidePhase.idle;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  Future<void> _switchMode() async {
    setState(() {
      _mode = _mode == AppMode.passenger
          ? AppMode.driver
          : AppMode.passenger;
    });

    // On mémorise le dernier mode dans les prefs.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kFasoCarLastModeKey,
      _mode == AppMode.passenger ? 'passenger' : 'driver',
    );
  }

  // --- FLOW COURSE DEMO ---

  void _requestRide() {
    if (_ridePhase != RidePhase.idle && _ridePhase != RidePhase.finished) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Une course est déjà en cours. Termine-la d’abord.'),
        ),
      );
      return;
    }

    setState(() {
      _ridePhase = RidePhase.searching;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (_ridePhase == RidePhase.searching) {
        setState(() {
          _ridePhase = RidePhase.driverAssigned;
        });
      }
    });
  }

  void _cancelRideRequest() {
    if (_ridePhase == RidePhase.searching ||
        _ridePhase == RidePhase.driverAssigned) {
      setState(() {
        _ridePhase = RidePhase.idle;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Course annulée.')),
      );
    }
  }

  void _driverAcceptRide() {
    if (_ridePhase == RidePhase.driverAssigned) {
      setState(() {
        _ridePhase = RidePhase.onTrip;
      });
    }
  }

  void _driverRejectRide() {
    if (_ridePhase == RidePhase.driverAssigned) {
      setState(() {
        _ridePhase = RidePhase.idle;
      });
    }
  }

  void _finishRide() {
    if (_ridePhase != RidePhase.onTrip) return;

    setState(() {
      _ridePhase = RidePhase.finished;
    });

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Course terminée 🎉',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ouaga centre → Ouaga 2000\nMontant simulé : 1 500 XOF',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.star_rounded,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Plus tard, on pourra ajouter l’évaluation du chauffeur ou du passager.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _ridePhase = RidePhase.idle;
                    });
                  },
                  child: const Text('Fermer'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Hero(
              tag: 'app-logo',
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_taxi_rounded, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Hero(
              tag: 'app-title',
              child: Text(
                'FasoCar',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          IconButton(
            tooltip: _mode == AppMode.passenger
                ? 'Passer en mode chauffeur (compte requis)'
                : 'Passer en mode passager',
            icon: Icon(
              _mode == AppMode.passenger
                  ? Icons.directions_car_filled_rounded
                  : Icons.person_rounded,
            ),
            onPressed: _switchMode,
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: cs.primary.withOpacity(0.15),
              child: Text(
                _mode == AppMode.passenger ? 'P' : 'C',
                style: TextStyle(
                  color: cs.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ModeBadge(mode: _mode),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _GlobalRidePhaseBanner(
                key: ValueKey(_ridePhase),
                phase: _ridePhase,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _buildBody(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        onDestinationSelected: (index) {
          setState(() {
            _tab = MainTab.values[index];
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Portefeuille',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_tab) {
      case MainTab.home:
        return _mode == AppMode.passenger
            ? PassengerHomeScreen(
                ridePhase: _ridePhase,
                onRequestRide: _requestRide,
                onCancelRide: _cancelRideRequest,
                passengerName: widget.userName,
              )
            : DriverHomeScreen(
                ridePhase: _ridePhase,
                onAcceptRide: _driverAcceptRide,
                onRejectRide: _driverRejectRide,
                onFinishRide: _finishRide,
                driverName: widget.userName,
              );
      case MainTab.wallet:
        return WalletScreen(mode: _mode);
      case MainTab.messages:
        return MessagesScreen(mode: _mode);
      case MainTab.profile:
        return ProfileScreen(mode: _mode, userName: widget.userName);
    }
  }
}

/// Bandeau état global de la course
class _GlobalRidePhaseBanner extends StatelessWidget {
  final RidePhase phase;

  const _GlobalRidePhaseBanner({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (phase == RidePhase.idle) return const SizedBox.shrink();

    IconData icon;
    String text;
    Color bg;
    Color fg;

    switch (phase) {
      case RidePhase.searching:
        icon = Icons.search_rounded;
        text = 'Recherche de chauffeur en cours...';
        bg = cs.primaryContainer.withOpacity(0.9);
        fg = cs.onPrimaryContainer;
        break;
      case RidePhase.driverAssigned:
        icon = Icons.notifications_active_rounded;
        text = 'Un chauffeur a été trouvé. En attente de confirmation.';
        bg = Colors.orangeAccent.withOpacity(0.15);
        fg = Colors.orange.shade900;
        break;
      case RidePhase.onTrip:
        icon = Icons.route_rounded;
        text = 'Course en cours.';
        bg = Colors.greenAccent.withOpacity(0.15);
        fg = Colors.green.shade900;
        break;
      case RidePhase.finished:
        icon = Icons.check_circle_rounded;
        text = 'Course terminée.';
        bg = cs.secondaryContainer.withOpacity(0.95);
        fg = cs.onSecondaryContainer;
        break;
      case RidePhase.idle:
        return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: fg.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              icon,
              key: ValueKey(icon),
              size: 18,
              color: fg,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                text,
                key: ValueKey(text),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: fg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge mode actuel
class _ModeBadge extends StatelessWidget {
  final AppMode mode;

  const _ModeBadge({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPassenger = mode == AppMode.passenger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(0.7),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isPassenger
                ? Icons.person_rounded
                : Icons.directions_car_filled_rounded,
            size: 18,
            color: cs.primary,
          ),
          const SizedBox(width: 8),
          Text(
            isPassenger ? 'Mode passager' : 'Mode chauffeur',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
