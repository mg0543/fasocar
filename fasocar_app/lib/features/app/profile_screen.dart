part of fasocar_app;

/// Clés utilisées pour stocker le compte dans SharedPreferences.
/// (On les réutilise aussi dans l’Auth.)
const String _kFasoCarFirstNameKey = 'fasocar_first_name';
const String _kFasoCarLastNameKey = 'fasocar_last_name';
const String _kFasoCarEmailKey = 'fasocar_email';
const String _kFasoCarPhoneKey = 'fasocar_phone';
const String _kFasoCarAgeKey = 'fasocar_age';
const String _kFasoCarDriverProfileCompletedKey =
    'fasocar_driver_profile_completed';
const String _kFasoCarDriverProfileVerifiedKey =
    'fasocar_driver_profile_verified';

class ProfileScreen extends StatefulWidget {
  final AppMode mode;
  final String userName;

  const ProfileScreen({
    super.key,
    required this.mode,
    required this.userName,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;

  String? _firstName;
  String? _lastName;
  String? _email;
  String? _phone;
  int? _age;

  bool _driverProfileCompleted = false;
  bool _driverProfileVerified = false;

  @override
  void initState() {
    super.initState();
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _firstName = prefs.getString(_kFasoCarFirstNameKey);
      _lastName = prefs.getString(_kFasoCarLastNameKey);
      _email = prefs.getString(_kFasoCarEmailKey);
      _phone = prefs.getString(_kFasoCarPhoneKey);
      _age = prefs.getInt(_kFasoCarAgeKey);

      _driverProfileCompleted =
          prefs.getBool(_kFasoCarDriverProfileCompletedKey) ?? false;
      _driverProfileVerified =
          prefs.getBool(_kFasoCarDriverProfileVerifiedKey) ?? false;

      _loading = false;
    });
  }

  String get _displayName {
    final parts = <String>[];
    if (_firstName != null && _firstName!.trim().isNotEmpty) {
      parts.add(_firstName!.trim());
    }
    if (_lastName != null && _lastName!.trim().isNotEmpty) {
      parts.add(_lastName!.trim());
    }
    if (parts.isNotEmpty) return parts.join(' ');
    return widget.userName;
  }

  String get _initials {
    final name = _displayName.trim();
    if (name.isEmpty) return '?';
    final first = name.substring(0, 1);
    return first.toUpperCase();
  }

  String get _modeLabel {
    return widget.mode == AppMode.passenger
        ? 'Passager'
        : 'Chauffeur partenaire';
  }

  Future<void> _confirmLogout() async {
    final cs = Theme.of(context).colorScheme;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Se déconnecter ?'),
          content: const Text(
            'Tu vas être déconnecté de ton compte sur cet appareil. '
            'Tu pourras te reconnecter plus tard avec tes identifiants.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: cs.error,
              ),
              child: const Text('Se déconnecter'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _logout();
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();

    // On "déconnecte" l’utilisateur sans supprimer complètement son compte local :
    // - on indique qu’il n’a plus de session active
    // - on oublie le dernier mode utilisé
    // Les infos (nom, e-mail, téléphone, mot de passe…) restent pour permettre une reconnexion.
    await prefs.setBool(_kFasoCarHasAccountKey, false);
    await prefs.remove(_kFasoCarLastModeKey);

    if (!mounted) return;

    // On renvoie l’utilisateur vers le flow d’auth complet.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (ctx) {
          return AuthFlow(
            onAuthenticated: (name, mode) {
              // Quand l’auth est OK, on affiche à nouveau le shell principal.
              Navigator.of(ctx).pushReplacement(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 450),
                  pageBuilder: (context, animation, secondaryAnimation) {
                    return FasoCarShell(
                      key: const ValueKey('app-shell'),
                      userName: name,
                      initialMode: mode,
                    );
                  },
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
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
            },
          );
        },
      ),
      (route) => false,
    );
  }

  void _openDriverProfileInfo() {
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profil chauffeur FasoCar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Plus tard, ici tu pourras ajouter :\n'
                '• Ton véhicule (immatriculation, marque, modèle)\n'
                '• Ton permis de conduire\n'
                '• Des pièces d’identité\n'
                '• Des infos sur tes trajets réguliers (Ouaga–Bobo, Ouaga–Abidjan, etc.)\n\n'
                'Pour l’instant, cette section est un aperçu de ce que fera la vraie version back-end.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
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

    if (_loading) {
      return Center(
        child: CircularProgressIndicator(color: cs.primary),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _buildHeader(cs),
        const SizedBox(height: 16),
        _buildAccountCard(cs),
        const SizedBox(height: 16),
        _buildDriverStatusCard(cs),
        const SizedBox(height: 24),
        _buildSecurityCard(cs),
        const SizedBox(height: 24),
        _buildLogoutButton(cs),
      ],
    );
  }

  Widget _buildHeader(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: cs.primary.withOpacity(0.15),
            child: Text(
              _initials,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Compte $_modeLabel FasoCar',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  widget.mode == AppMode.passenger
                      ? Icons.person_rounded
                      : Icons.directions_car_filled_rounded,
                  size: 16,
                  color: cs.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  _modeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(ColorScheme cs) {
    String emailLabel =
        _email != null && _email!.isNotEmpty ? _email! : 'Non renseigné';
    String phoneLabel =
        _phone != null && _phone!.isNotEmpty ? _phone! : 'Non renseigné';
    String ageLabel =
        _age != null && _age! > 0 ? '$_age ans' : 'Non renseigné';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations du compte',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          _ProfileInfoRow(
            icon: Icons.badge_rounded,
            label: 'Nom complet',
            value: _displayName,
          ),
          const SizedBox(height: 6),
          _ProfileInfoRow(
            icon: Icons.email_rounded,
            label: 'E-mail',
            value: emailLabel,
          ),
          const SizedBox(height: 6),
          _ProfileInfoRow(
            icon: Icons.phone_iphone_rounded,
            label: 'Téléphone',
            value: phoneLabel,
          ),
          const SizedBox(height: 6),
          _ProfileInfoRow(
            icon: Icons.cake_rounded,
            label: 'Âge',
            value: ageLabel,
          ),
          const SizedBox(height: 6),
          _ProfileInfoRow(
            icon: Icons.verified_user_rounded,
            label: 'Type de compte',
            value: _modeLabel,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                // Plus tard : ouvrir un écran d’édition.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Édition du profil (mock). On connectera ça au backend plus tard.',
                    ),
                  ),
                );
              },
              child: const Text(
                'Modifier mes infos',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverStatusCard(ColorScheme cs) {
    String title;
    String description;
    IconData icon;
    Color iconColor;

    if (!_driverProfileCompleted) {
      title = 'Profil chauffeur non configuré';
      description =
          'Pour activer un vrai mode chauffeur sérieux (véhicule, pièces, etc.), '
          'tu pourras créer un profil chauffeur complet.\n\n'
          'Dans cette première version, c’est juste une vue de démonstration.';
      icon = Icons.groups_rounded;
      iconColor = cs.primary;
    } else if (!_driverProfileVerified) {
      title = 'Profil chauffeur en cours de validation';
      description =
          'Tes informations chauffeur ont été envoyées. Une fois validées, '
          'tu apparaîtras comme chauffeur officiel sur FasoCar.';
      icon = Icons.verified_rounded;
      iconColor = Colors.orange.shade700;
    } else {
      title = 'Profil chauffeur validé';
      description =
          'Ton profil chauffeur est validé. Tu peux recevoir des trajets '
          'inter-ville et covoiturage (Ouaga–Bobo, Ouaga–Abidjan, etc.).';
      icon = Icons.emoji_events_rounded;
      iconColor = Colors.green.shade700;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _openDriverProfileInfo,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              child: Text(
                !_driverProfileCompleted
                    ? 'Voir le futur profil chauffeur'
                    : 'Voir les détails chauffeur',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sécurité & assistance',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          _ProfileActionRow(
            icon: Icons.lock_rounded,
            title: 'Modifier mon mot de passe',
            subtitle:
                'Plus tard, tu pourras changer ton mot de passe depuis cette section.',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Modification du mot de passe (mock).',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          _ProfileActionRow(
            icon: Icons.help_outline_rounded,
            title: 'Centre d’aide FasoCar',
            subtitle:
                'FAQ, contact support, signalement de problème (mock).',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Centre d’aide (mock). On ouvrira une vraie page plus tard.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          _ProfileActionRow(
            icon: Icons.description_outlined,
            title: 'Conditions & confidentialité',
            subtitle:
                'Résumé des règles d’utilisation et de la protection des données.',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Conditions & confidentialité (mock).',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Session',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _confirmLogout,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red.shade700,
            side: BorderSide(color: Colors.red.shade300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text(
            'Se déconnecter',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Ligne de texte simple "label : valeur"
class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: cs.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Ligne actionable avec sous-titre (sécurité, aide, etc.)
class _ProfileActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: cs.primary),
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
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
