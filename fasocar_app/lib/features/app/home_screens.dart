part of fasocar_app;

/// ---------- DEMO DATA HELPERS (pour l’UI, en attendant un vrai backend) ----------

const List<RecentPlace> _kDemoRecentPlaces = [
  RecentPlace(
    id: 'home',
    kind: PlaceKind.home,
    title: 'Maison',
    subtitle: 'Ouaga 2000, Zone C',
  ),
  RecentPlace(
    id: 'work',
    kind: PlaceKind.work,
    title: 'Travail',
    subtitle: 'Centre-ville, Avenue Kadiogo',
  ),
  RecentPlace(
    id: 'school',
    kind: PlaceKind.school,
    title: 'Université',
    subtitle: 'Université Joseph Ki-Zerbo',
  ),
];

List<TripHistoryItem> _demoTripHistoryItems() {
  final now = DateTime.now();

  return [
    TripHistoryItem(
      id: 't1',
      fromLabel: 'Ouaga centre',
      toLabel: 'Ouaga 2000',
      dateTime: now.subtract(const Duration(hours: 2)),
      priceXof: 1500,
      rating: 5,
    ),
    TripHistoryItem(
      id: 't2',
      fromLabel: 'Patte d’oie',
      toLabel: 'Université JKZ',
      dateTime: now.subtract(const Duration(days: 1, hours: 3)),
      priceXof: 1200,
      rating: 4,
    ),
    TripHistoryItem(
      id: 't3',
      fromLabel: 'Tampouy',
      toLabel: 'Zone 1',
      dateTime: now.subtract(const Duration(days: 3, hours: 5)),
      priceXof: 900,
      rating: 5,
    ),
  ];
}

String _formatTripDateLabel(DateTime dateTime) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final yesterday = today.subtract(const Duration(days: 1));

  String dayLabel;
  if (date == today) {
    dayLabel = 'Aujourd’hui';
  } else if (date == yesterday) {
    dayLabel = 'Hier';
  } else {
    const months = [
      '',
      'janv',
      'févr',
      'mars',
      'avr',
      'mai',
      'juin',
      'juil',
      'août',
      'sept',
      'oct',
      'nov',
      'déc',
    ];
    final monthLabel = months[dateTime.month];
    dayLabel = '${dateTime.day} $monthLabel';
  }

  final hh = dateTime.hour.toString().padLeft(2, '0');
  final mm = dateTime.minute.toString().padLeft(2, '0');
  return '$dayLabel • $hh:$mm';
}

const List<CarpoolRouteSuggestion> _kDemoBfCarpoolRoutes = [
  CarpoolRouteSuggestion(
    id: 'bf1',
    routeLabel: 'Ouagadougou → Bobo-Dioulasso',
    subtitle: 'Très demandé les vendredis & dimanches',
    priceFromLabel: '8 000 XOF',
    frequencyLabel: 'Plusieurs trajets / semaine',
    scope: CarpoolScope.burkinaFaso,
  ),
  CarpoolRouteSuggestion(
    id: 'bf2',
    routeLabel: 'Ouagadougou → Koudougou',
    subtitle: 'Trajets réguliers en semaine',
    priceFromLabel: '3 500 XOF',
    frequencyLabel: 'Quotidien',
    scope: CarpoolScope.burkinaFaso,
  ),
  CarpoolRouteSuggestion(
    id: 'bf3',
    routeLabel: 'Bobo-Dioulasso → Ouahigouya',
    subtitle: 'Idéal pour les grands déplacements',
    priceFromLabel: '9 000 XOF',
    frequencyLabel: '2–3 trajets / semaine',
    scope: CarpoolScope.burkinaFaso,
  ),
];

const List<CarpoolRouteSuggestion> _kDemoIntlCarpoolRoutes = [
  CarpoolRouteSuggestion(
    id: 'int1',
    routeLabel: 'Ouagadougou → Abidjan',
    subtitle: 'Passage par Bobo, Banfora, frontière CI',
    priceFromLabel: '25 000 XOF',
    frequencyLabel: 'Souvent les week-ends',
    countryLabel: 'Côte d’Ivoire',
    scope: CarpoolScope.international,
  ),
  CarpoolRouteSuggestion(
    id: 'int2',
    routeLabel: 'Ouagadougou → Accra',
    subtitle: 'Par Pô • Frontière Ghana',
    priceFromLabel: '22 000 XOF',
    frequencyLabel: 'Plusieurs fois / mois',
    countryLabel: 'Ghana',
    scope: CarpoolScope.international,
  ),
  CarpoolRouteSuggestion(
    id: 'int3',
    routeLabel: 'Ouagadougou → Bamako',
    subtitle: 'Par Bobo • Sikasso',
    priceFromLabel: '27 000 XOF',
    frequencyLabel: '1–2 trajets / semaine',
    countryLabel: 'Mali',
    scope: CarpoolScope.international,
  ),
  CarpoolRouteSuggestion(
    id: 'int4',
    routeLabel: 'Ouagadougou → Niamey',
    subtitle: 'Via Fada N’Gourma • frontière Niger',
    priceFromLabel: '20 000 XOF',
    frequencyLabel: 'Selon la demande',
    countryLabel: 'Niger',
    scope: CarpoolScope.international,
  ),
];

/// ---------- MINI MAP (UI, sans plugin) ----------

class FasoMapMock extends StatelessWidget {
  final AppMode mode;
  final RidePhase phase;

  const FasoMapMock({
    super.key,
    required this.mode,
    required this.phase,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0D47A1),
            Color(0xFF00897B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: _AnimatedParticles(),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _FakeMapRoadPainter(),
            ),
          ),
          const Positioned(
            left: 32,
            top: 40,
            child: _MapPoint(
              color: Colors.lightGreenAccent,
              label: 'Départ',
            ),
          ),
          const Positioned(
            right: 24,
            bottom: 40,
            child: _MapPoint(
              color: Colors.amberAccent,
              label: 'Arrivée',
            ),
          ),
          Positioned(
            left: 100,
            top: 90,
            child: _MapAvatar(
              mode: mode,
              phase: phase,
            ),
          ),
          Positioned(
            left: 14,
            top: 14,
            child: _MapPhaseBadge(phase: phase),
          ),
          Positioned(
            left: 16,
            bottom: 14,
            child: Text(
              mode == AppMode.passenger
                  ? 'Vue passager (mock carte)'
                  : 'Vue chauffeur (mock carte)',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPhaseBadge extends StatelessWidget {
  final RidePhase phase;

  const _MapPhaseBadge({required this.phase});

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.gps_fixed_rounded;
    String text = 'En attente d’une course';

    switch (phase) {
      case RidePhase.idle:
        icon = Icons.gps_fixed_rounded;
        text = 'En attente d’une course';
        break;
      case RidePhase.searching:
        icon = Icons.search_rounded;
        text = 'Recherche de chauffeur...';
        break;
      case RidePhase.driverAssigned:
        icon = Icons.directions_car_filled_rounded;
        text = 'Chauffeur trouvé';
        break;
      case RidePhase.onTrip:
        icon = Icons.navigation_rounded;
        text = 'Course en cours';
        break;
      case RidePhase.finished:
        icon = Icons.check_circle_rounded;
        text = 'Course terminée';
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Colors.black54,
            Colors.black45,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Icon(
              icon,
              key: ValueKey(icon),
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              text,
              key: ValueKey(text),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FakeMapRoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dashedRoadPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(20, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.3,
        size.width * 0.6,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.8,
        size.width - 20,
        size.height * 0.2,
      );

    canvas.drawPath(path, roadPaint);

    const dashWidth = 10.0;
    const dashSpace = 6.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final segment = metric.extractPath(
          distance,
          distance + dashWidth,
        );
        canvas.drawPath(segment, dashedRoadPaint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AnimatedParticles extends StatefulWidget {
  const _AnimatedParticles({super.key});

  @override
  State<_AnimatedParticles> createState() => _AnimatedParticlesState();
}

class _AnimatedParticlesState extends State<_AnimatedParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _ParticlesPainter(progress: _controller.value),
        );
      },
    );
  }
}

class _ParticlesPainter extends CustomPainter {
  final double progress;

  _ParticlesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    const int count = 10;

    for (int i = 0; i < count; i++) {
      final t = (progress + i / count) % 1.0;
      final dx = size.width * (0.15 + 0.7 * t);
      final dy =
          size.height * (0.2 + 0.6 * ((progress * 1.3 + i * 0.37) % 1.0));

      final num rf = (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
      final radiusFactor = rf.toDouble();
      final radius = 2.0 + 3.0 * (0.5 + 0.5 * radiusFactor);

      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _MapPoint extends StatelessWidget {
  final Color color;
  final String label;

  const _MapPoint({
    super.key,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.25),
          ),
          child: Center(
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _MapAvatar extends StatelessWidget {
  final AppMode mode;
  final RidePhase phase;

  const _MapAvatar({
    super.key,
    required this.mode,
    required this.phase,
  });

  @override
  Widget build(BuildContext context) {
    final icon = mode == AppMode.passenger
        ? Icons.person_pin_circle_rounded
        : Icons.local_taxi_rounded;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        shape: BoxShape.circle,
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Icon(
          icon,
          size: 18,
          color: mode == AppMode.passenger ? Colors.blue : Colors.amber,
        ),
      ),
    );
  }
}

/// ---------- COMMON ANIMATED WIDGETS (SHIMMER, PULSE) ----------
/// Renommés pour éviter les collisions avec d’autres fichiers de la librairie.

class _HomeShimmer extends StatefulWidget {
  final Widget child;

  const _HomeShimmer({super.key, required this.child});

  @override
  State<_HomeShimmer> createState() => _HomeShimmerState();
}

class _HomeShimmerState extends State<_HomeShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 - 0.4 + 2 * _controller.value, 0),
              end: Alignment(1.0 + 0.4 + 2 * _controller.value, 0),
              colors: [
                Colors.white.withOpacity(0.0),
                Colors.white.withOpacity(0.6),
                Colors.white.withOpacity(0.0),
              ],
              stops: const [0.2, 0.5, 0.8],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
    );
  }
}

class _HomePulsatingButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final BorderRadius? borderRadius;

  const _HomePulsatingButton({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius,
  });

  @override
  State<_HomePulsatingButton> createState() => _HomePulsatingButtonState();
}

class _HomePulsatingButtonState extends State<_HomePulsatingButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat(reverse: true);

  late final Animation<double> _scale = Tween<double>(begin: 1.0, end: 1.06)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(20);
    return ScaleTransition(
      scale: _scale,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: radius,
        child: widget.child,
      ),
    );
  }
}

/// ---------- HOME PASSAGER ----------

class PassengerHomeScreen extends StatefulWidget {
  final RidePhase ridePhase;
  final VoidCallback onRequestRide;
  final VoidCallback onCancelRide;
  final String passengerName;

  const PassengerHomeScreen({
    super.key,
    required this.ridePhase,
    required this.onRequestRide,
    required this.onCancelRide,
    required this.passengerName,
  });

  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends State<PassengerHomeScreen> {
  bool _liveLocationEnabled = false;
  RideCategory _category = RideCategory.city;
  double _scrollOffset = 0;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  void _openPassengerCarpoolSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => const _PassengerCarpoolSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fadeNum = (_scrollOffset / 80).clamp(0.0, 1.0);
    final headerOpacity = (1.0 - fadeNum).toDouble();

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical &&
            notification is ScrollUpdateNotification) {
          setState(() {
            _scrollOffset = notification.metrics.pixels;
          });
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: headerOpacity.clamp(0.0, 1.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, ${widget.passengerName} 👋',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Où allons-nous aujourd’hui ?',
                  style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _RideCategoryChipsRow(
            selected: _category,
            onChanged: (cat) {
              setState(() {
                _category = cat;
              });
            },
          ),
          const SizedBox(height: 12),
          Transform.translate(
            offset: Offset(0, -_scrollOffset * 0.08),
            child: FasoMapMock(
              mode: AppMode.passenger,
              phase: widget.ridePhase,
            ),
          ),
          const SizedBox(height: 12),
          _QuickActionsRow(
            category: _category,
            onCarpoolTap: _openPassengerCarpoolSheet,
          ),
          const SizedBox(height: 12),
          if (widget.ridePhase == RidePhase.searching)
            const _LocalPhaseInfo(
              icon: Icons.search_rounded,
              text: 'Nous vérifions les chauffeurs autour de toi…',
            )
          else if (widget.ridePhase == RidePhase.driverAssigned)
            const _LocalPhaseInfo(
              icon: Icons.directions_car_filled_rounded,
              text: 'Un chauffeur proche a été trouvé. Prépare-toi à partir.',
            )
          else if (widget.ridePhase == RidePhase.onTrip)
            const _LocalPhaseInfo(
              icon: Icons.navigation_rounded,
              text:
                  'Trajet en cours. Tu peux partager ta localisation en direct.',
            ),
          const SizedBox(height: 12),
          _RideSearchCard(
            ridePhase: widget.ridePhase,
            category: _category,
            onShareLiveLocation: _toggleLiveLocation,
            onRequestRide: widget.onRequestRide,
            onCancelRide: widget.onCancelRide,
          ),
          const SizedBox(height: 16),
          const _RecentPlacesSection(),
          const SizedBox(height: 16),
          _LiveLocationCard(
            enabled: _liveLocationEnabled,
            onToggle: _toggleLiveLocation,
          ),
          const SizedBox(height: 16),
          const _SafetyAndTipsSection(),
          const SizedBox(height: 16),
          const _TripHistoryPreviewSection(),
        ],
      ),
    );
  }

  void _toggleLiveLocation() {
    setState(() {
      _liveLocationEnabled = !_liveLocationEnabled;
    });

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        const contacts = [
          'Maman',
          'Frère Abdoul',
          'Ami(e) de confiance',
        ];

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _liveLocationEnabled
                    ? 'Partage de localisation activé'
                    : 'Partage de localisation désactivé',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _liveLocationEnabled
                    ? 'Sélectionne à qui tu veux partager ton trajet en direct. Dans une vraie version, on enverrait un lien sécurisé via SMS/WhatsApp.'
                    : 'Tu peux réactiver le partage à tout moment depuis l’accueil ou la carte.',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              ...contacts.map(
                (c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: cs.primary.withOpacity(0.15),
                    child: Text(
                      c[0],
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    c,
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: Switch(
                    value: _liveLocationEnabled,
                    onChanged: (_) {},
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.link_rounded, size: 18),
                label: const Text('Copier un lien de suivi (mock)'),
              ),
              const SizedBox(height: 12),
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
}

class _QuickActionsRow extends StatelessWidget {
  final RideCategory category;
  final VoidCallback? onCarpoolTap;

  const _QuickActionsRow({
    super.key,
    required this.category,
    this.onCarpoolTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color borderFor(RideCategory cat) {
      return category == cat
          ? cs.primary.withOpacity(0.6)
          : cs.outlineVariant.withOpacity(0.4);
    }

    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _QuickActionCard(
            icon: Icons.flash_on_rounded,
            title: 'Faso Express',
            subtitle: 'Courses rapides en ville',
            borderColor: borderFor(RideCategory.city),
          ),
          const SizedBox(width: 10),
          _QuickActionCard(
            icon: Icons.event_rounded,
            title: 'Programmer',
            subtitle: 'Trajet pour plus tard',
            borderColor: borderFor(RideCategory.intercity),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Planification de trajets (mock). On connectera au backend plus tard.',
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          _QuickActionCard(
            icon: Icons.groups_rounded,
            title: 'Covoiturage',
            subtitle: 'BF & pays voisins',
            borderColor: borderFor(RideCategory.carpool),
            onTap: onCarpoolTap,
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color borderColor;
  final VoidCallback? onTap;

  const _QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap ??
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('$title (mock) – action à connecter plus tard.'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 18, color: cs.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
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

class _RideCategoryChipsRow extends StatelessWidget {
  final RideCategory selected;
  final ValueChanged<RideCategory> onChanged;

  const _RideCategoryChipsRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget buildChip(RideCategory cat, String label, IconData icon) {
      final bool isSelected = selected == cat;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(cat),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? cs.primary
                  : cs.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(22),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: cs.primary.withOpacity(0.45),
                        blurRadius: 20,
                        spreadRadius: 1.2,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        buildChip(
            RideCategory.city, 'En ville', Icons.location_city_rounded),
        buildChip(
            RideCategory.intercity, 'Inter-ville', Icons.alt_route_rounded),
        buildChip(
            RideCategory.carpool, 'Covoiturage', Icons.groups_rounded),
      ],
    );
  }
}

class _LocalPhaseInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _LocalPhaseInfo({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _RideSearchCard extends StatelessWidget {
  final RidePhase ridePhase;
  final RideCategory category;
  final VoidCallback onShareLiveLocation;
  final VoidCallback onRequestRide;
  final VoidCallback onCancelRide;

  const _RideSearchCard({
    super.key,
    required this.ridePhase,
    required this.category,
    required this.onShareLiveLocation,
    required this.onRequestRide,
    required this.onCancelRide,
  });

  String _categoryLabel() {
    switch (category) {
      case RideCategory.city:
        return 'Course rapide en ville';
      case RideCategory.intercity:
        return 'Trajet inter-ville';
      case RideCategory.carpool:
        return 'Covoiturage BF & voisins';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    late final Widget actionWidget;

    if (ridePhase == RidePhase.idle || ridePhase == RidePhase.finished) {
      actionWidget = _HomePulsatingButton(
        onTap: onRequestRide,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(Icons.local_taxi_rounded, size: 16, color: cs.primary),
              const SizedBox(width: 4),
              Text(
                _categoryLabel(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
            ],
          ),
        ),
      );
    } else if (ridePhase == RidePhase.searching) {
      actionWidget = _HomeShimmer(
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: cs.primary,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Recherche en cours...',
              style: TextStyle(fontSize: 11),
            ),
            const SizedBox(width: 6),
            TextButton(
              onPressed: onCancelRide,
              child: const Text(
                'Annuler',
                style: TextStyle(fontSize: 11),
              ),
            )
          ],
        ),
      );
    } else if (ridePhase == RidePhase.driverAssigned) {
      actionWidget = const Text(
        'Chauffeur trouvé, confirmation en cours…',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      );
    } else {
      actionWidget = const Text(
        'Trajet en cours…',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface.withOpacity(0.82),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: cs.primary.withOpacity(0.08),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.radio_button_checked,
                      size: 18, color: cs.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Votre position actuelle',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: onShareLiveLocation,
                    child: const Text(
                      'Partager en direct',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: cs.outlineVariant.withOpacity(0.5), height: 20),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 18, color: cs.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Où allons-nous ?',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  actionWidget,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentPlacesSection extends StatelessWidget {
  const _RecentPlacesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = _kDemoRecentPlaces;

    IconData _iconForPlace(PlaceKind kind) {
      switch (kind) {
        case PlaceKind.home:
          return Icons.home_rounded;
        case PlaceKind.work:
          return Icons.work_rounded;
        case PlaceKind.school:
          return Icons.school_rounded;
        case PlaceKind.other:
          return Icons.place_rounded;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Récents & favoris',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final place = items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Préparation d’un trajet vers "${place.title}" (mock, à connecter au moteur de recherche).',
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 180,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: cs.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _iconForPlace(place.kind),
                        size: 18,
                        color: cs.primary,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        place.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        place.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LiveLocationCard extends StatelessWidget {
  final bool enabled;
  final VoidCallback onToggle;

  const _LiveLocationCard({
    super.key,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withOpacity(0.9),
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            cs.primaryContainer.withOpacity(0.95),
            cs.primary.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.onPrimary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.share_location_rounded,
              color: cs.onPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              enabled
                  ? 'Localisation en direct partagée.\nTon trajet peut être suivi par un proche.'
                  : 'Partage ta localisation en temps réel à un proche pour plus de sécurité.',
              style: TextStyle(
                fontSize: 13,
                color: cs.onPrimary,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: enabled,
            activeColor: cs.onPrimary,
            activeTrackColor: cs.onPrimary.withOpacity(0.4),
            onChanged: (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}

class _SafetyAndTipsSection extends StatelessWidget {
  const _SafetyAndTipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sécurité & astuces',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: const [
            Expanded(
              child: _MiniInfoCard(
                icon: Icons.shield_rounded,
                title: 'Contact d’urgence',
                description:
                    'Ajoute un proche pour partager facilement tes trajets.',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _MiniInfoCard(
                icon: Icons.star_rate_rounded,
                title: 'Chauffeurs notés',
                description:
                    'Les chauffeurs les mieux notés sont favoris pour toi.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _MiniInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _TripHistoryPreviewSection extends StatelessWidget {
  const _TripHistoryPreviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final trips = _demoTripHistoryItems();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Derniers trajets',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        ...trips.take(2).map(
          (t) => _PastTripItem(
            title: t.title,
            date: _formatTripDateLabel(t.dateTime),
            price: t.priceLabel,
            rating: t.rating,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                showDragHandle: true,
                builder: (ctx) {
                  return const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: _TripHistoryFullSheet(),
                  );
                },
              );
            },
            child: const Text('Voir tout l’historique'),
          ),
        ),
      ],
    );
  }
}

class _PastTripItem extends StatelessWidget {
  final String title;
  final String date;
  final String price;
  final int rating;

  const _PastTripItem({
    super.key,
    required this.title,
    required this.date,
    required this.price,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                Icon(Icons.local_taxi_rounded, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ...List.generate(
                      5,
                      (index) => Icon(
                        index < rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 12,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            price,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TripHistoryFullSheet extends StatelessWidget {
  const _TripHistoryFullSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final trips = _demoTripHistoryItems();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Historique des trajets',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dans la vraie app, cette liste viendra de ton compte backend FasoCar.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              ...trips.map(
                (t) => _PastTripItem(
                  title: t.title,
                  date: _formatTripDateLabel(t.dateTime),
                  price: t.priceLabel,
                  rating: t.rating,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ---------- FEUILLE PASSAGER : COVOITURAGE ----------

class _PassengerCarpoolSheet extends StatelessWidget {
  const _PassengerCarpoolSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Covoiturage FasoCar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Inspiration BlaBlaCar, mais adapté pour le Burkina et les pays voisins. Choisis une route pour voir les trajets (mock).',
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  Text(
                    'Au Burkina Faso',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._kDemoBfCarpoolRoutes.map(
                    (r) => _CarpoolRouteCard(
                      route: r.routeLabel,
                      subtitle: r.subtitle,
                      priceFrom: r.priceFromLabel,
                      frequency: r.frequencyLabel,
                      countryLabel: r.countryLabel,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Vers les pays frontaliers',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._kDemoIntlCarpoolRoutes.map(
                    (r) => _CarpoolRouteCard(
                      route: r.routeLabel,
                      subtitle: r.subtitle,
                      priceFrom: r.priceFromLabel,
                      frequency: r.frequencyLabel,
                      countryLabel: r.countryLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Plus tard, cette liste sera filtrée automatiquement selon ta position (Ouaga, Bobo, etc.), la date et le pays.',
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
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

class _CarpoolRouteCard extends StatelessWidget {
  final String route;
  final String subtitle;
  final String priceFrom;
  final String frequency;
  final String? countryLabel;

  const _CarpoolRouteCard({
    super.key,
    required this.route,
    required this.subtitle,
    required this.priceFrom,
    required this.frequency,
    this.countryLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.directions_car_filled_rounded,
              size: 20,
              color: cs.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  route,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Dès $priceFrom',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.schedule_rounded,
                      size: 12,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      frequency,
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (countryLabel != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.public_rounded,
                        size: 12,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        countryLabel!,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Liste des trajets pour $route (mock pour l’instant).',
                  ),
                ),
              );
            },
            child: const Text(
              'Voir trajets',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------- HOME CHAUFFEUR ----------

class DriverHomeScreen extends StatefulWidget {
  final RidePhase ridePhase;
  final VoidCallback onAcceptRide;
  final VoidCallback onRejectRide;
  final VoidCallback onFinishRide;
  final String driverName;

  const DriverHomeScreen({
    super.key,
    required this.ridePhase,
    required this.onAcceptRide,
    required this.onRejectRide,
    required this.onFinishRide,
    required this.driverName,
  });

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  bool _isAvailable = true;

  void _openDriverCarpoolSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => const _DriverCarpoolSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Bonjour, ${widget.driverName} 🚗',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _isAvailable
              ? 'Tu es actuellement disponible pour de nouvelles courses.'
              : 'Tu es en pause, réactive-toi quand tu es prêt.',
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        FasoMapMock(mode: AppMode.driver, phase: widget.ridePhase),
        const SizedBox(height: 16),
        _DriverStatusCard(
          isAvailable: _isAvailable,
          onToggle: () {
            setState(() {
              _isAvailable = !_isAvailable;
            });
          },
        ),
        const SizedBox(height: 12),
        _DriverDaySummary(
          isAvailable: _isAvailable,
          ridePhase: widget.ridePhase,
        ),
        const SizedBox(height: 16),
        if (widget.ridePhase == RidePhase.driverAssigned)
          _IncomingRideCard(
            onAccept: widget.onAcceptRide,
            onReject: widget.onRejectRide,
          )
        else if (widget.ridePhase == RidePhase.onTrip)
          _OngoingRideCard(onFinish: widget.onFinishRide),
        if (widget.ridePhase == RidePhase.driverAssigned ||
            widget.ridePhase == RidePhase.onTrip)
          const SizedBox(height: 16),
        const _DriverStatsRow(),
        const SizedBox(height: 16),
        _DriverCarpoolEntryCard(onTap: _openDriverCarpoolSheet),
        const SizedBox(height: 16),
        const _NextRidePreviewCard(),
        const SizedBox(height: 16),
        const _DriverQualityCard(),
      ],
    );
  }
}

class _DriverStatusCard extends StatelessWidget {
  final bool isAvailable;
  final VoidCallback onToggle;

  const _DriverStatusCard({
    super.key,
    required this.isAvailable,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final bgColor = isAvailable
        ? cs.primaryContainer.withOpacity(0.9)
        : cs.surface.withOpacity(0.9);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isAvailable
                  ? Colors.transparent
                  : cs.outlineVariant.withOpacity(0.6),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isAvailable
                    ? Icons.toggle_on_rounded
                    : Icons.toggle_off_rounded,
                size: 32,
                color: isAvailable ? cs.primary : cs.outline,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isAvailable
                      ? 'Tu es en ligne.\nLes passagers proches peuvent te voir.'
                      : 'Tu es hors ligne.\nRemets-toi en ligne pour recevoir des courses.',
                  style: TextStyle(
                    fontSize: 13,
                    color:
                        isAvailable ? cs.onPrimaryContainer : cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: isAvailable,
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverDaySummary extends StatelessWidget {
  final bool isAvailable;
  final RidePhase ridePhase;

  const _DriverDaySummary({
    super.key,
    required this.isAvailable,
    required this.ridePhase,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    String statusLabel;
    IconData statusIcon;
    if (!isAvailable) {
      statusLabel = 'En pause';
      statusIcon = Icons.pause_circle_filled_rounded;
    } else if (ridePhase == RidePhase.onTrip) {
      statusLabel = 'En course';
      statusIcon = Icons.navigation_rounded;
    } else if (ridePhase == RidePhase.driverAssigned) {
      statusLabel = 'Course en attente';
      statusIcon = Icons.notifications_active_rounded;
    } else {
      statusLabel = 'Disponible';
      statusIcon = Icons.check_circle_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(0.95),
            Colors.orange.shade700.withOpacity(0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.onPrimary.withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(statusIcon, color: cs.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Résumé de ta journée',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onPrimary.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    _DriverSummaryItem(
                      label: 'Courses',
                      value: '4',
                    ),
                    SizedBox(width: 12),
                    _DriverSummaryItem(
                      label: 'Revenus',
                      value: '7 500 XOF',
                    ),
                    SizedBox(width: 12),
                    _DriverSummaryItem(
                      label: 'Acceptation',
                      value: '98%',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverSummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _DriverSummaryItem({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: cs.onPrimary.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: cs.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomingRideCard extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _IncomingRideCard({
    super.key,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active_rounded,
                  color: Colors.orange.shade700),
              const SizedBox(width: 8),
              const Text(
                'Nouvelle course à proximité',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Passager : Jean\nItinéraire : Ouaga centre → Ouaga 2000\nPrix estimé : 1 500 XOF',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  child: const Text('Refuser'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  child: const Text('Accepter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OngoingRideCard extends StatelessWidget {
  final VoidCallback onFinish;

  const _OngoingRideCard({
    super.key,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withOpacity(0.95),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.onPrimaryContainer.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.navigation_rounded,
                color: cs.onPrimaryContainer),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Course en cours : Ouaga centre → Ouaga 2000\nPense à terminer la course à l’arrivée.',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onFinish,
            style: ElevatedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: const Text(
              'Terminer',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverStatsRow extends StatelessWidget {
  const _DriverStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: _MiniStatCard(
            label: 'Courses aujourd’hui',
            value: '4',
            icon: Icons.local_taxi_rounded,
            color: cs.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Revenus estimés',
            value: '7 500 XOF',
            icon: Icons.payments_rounded,
            color: Colors.orange.shade700,
          ),
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCarpoolEntryCard extends StatelessWidget {
  final VoidCallback onTap;

  const _DriverCarpoolEntryCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.groups_rounded,
              color: cs.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Covoiturage & inter-ville',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Gère tes trajets Ouaga–Bobo, Ouaga–Abidjan, etc. (annonces type BlaBlaCar).',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onTap,
            child: const Text(
              'Gérer',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------- FEUILLE CHAUFFEUR : COVOITURAGE ----------

class _DriverCarpoolSheet extends StatefulWidget {
  const _DriverCarpoolSheet({super.key});

  @override
  State<_DriverCarpoolSheet> createState() => _DriverCarpoolSheetState();
}

class _DriverCarpoolSheetState extends State<_DriverCarpoolSheet> {
  int _tab = 0; // 0 = annonces, 1 = demandes, 2 = créer

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Covoiturage chauffeur',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Publie et gère tes trajets réguliers (Ouaga–Bobo, Ouaga–Abidjan, etc.).',
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            _buildTabs(cs),
            const SizedBox(height: 8),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  _DriverCarpoolAnnouncementsList(),
                  _DriverCarpoolRequestsList(),
                  _DriverCarpoolCreateForm(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs(ColorScheme cs) {
    Widget buildTab(int index, String label, IconData icon) {
      final bool selected = _tab == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _tab = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color:
                  selected ? cs.primary : cs.surfaceVariant.withOpacity(0.6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        buildTab(0, 'Mes annonces', Icons.directions_car_rounded),
        buildTab(1, 'Demandes reçues', Icons.person_search_rounded),
        buildTab(2, 'Créer une annonce', Icons.add_circle_rounded),
      ],
    );
  }
}

class _DriverCarpoolAnnouncementsList extends StatelessWidget {
  const _DriverCarpoolAnnouncementsList({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final annonces = [
      {
        'route': 'Ouagadougou → Bobo-Dioulasso',
        'date': 'Tous les vendredis • 14:00',
        'price': '8 000 XOF / place',
        'seats': '3 places restantes',
      },
      {
        'route': 'Ouagadougou → Koudougou',
        'date': 'Lundi, Mercredi • 07:00',
        'price': '3 500 XOF / place',
        'seats': '2 places restantes',
      },
      {
        'route': 'Ouagadougou → Abidjan',
        'date': 'Prochain départ : 12 janv • 06:00',
        'price': '25 000 XOF / place',
        'seats': '4 places restantes',
      },
    ];

    if (annonces.isEmpty) {
      return Center(
        child: Text(
          'Tu n’as pas encore d’annonce de covoiturage.\nCrée ton premier trajet pour le Burkina ou les pays voisins.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: cs.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 12),
      itemCount: annonces.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final a = annonces[index];
        return _DriverCarpoolAnnouncementItem(
          route: a['route']! as String,
          dateLabel: a['date']! as String,
          price: a['price']! as String,
          seatsLabel: a['seats']! as String,
        );
      },
    );
  }
}

class _DriverCarpoolAnnouncementItem extends StatelessWidget {
  final String route;
  final String dateLabel;
  final String price;
  final String seatsLabel;

  const _DriverCarpoolAnnouncementItem({
    super.key,
    required this.route,
    required this.dateLabel,
    required this.price,
    required this.seatsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.directions_car_filled_rounded,
                  size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  route,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.event_rounded,
                  size: 14, color: cs.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  dateLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.event_seat_rounded,
                  size: 14, color: cs.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                seatsLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Éditer l’annonce "$route" (mock).'),
                    ),
                  );
                },
                child: const Text(
                  'Modifier',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Annonce mise en pause (mock).',
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Mettre en pause',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriverCarpoolRequestsList extends StatelessWidget {
  const _DriverCarpoolRequestsList({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final demandes = [
      {
        'name': 'Issa',
        'route': 'Ouaga → Bobo',
        'date': 'Vendredi • 14:00',
        'seats': '2 places',
      },
      {
        'name': 'Awa',
        'route': 'Ouaga → Abidjan',
        'date': '12 janv • 06:00',
        'seats': '1 place',
      },
    ];

    if (demandes.isEmpty) {
      return Center(
        child: Text(
          'Pas encore de demandes sur tes annonces.\nPlus tard, tu verras ici les passagers intéressés.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: cs.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 12),
      itemCount: demandes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final d = demandes[index];
        return _DriverCarpoolRequestItem(
          name: d['name']! as String,
          route: d['route']! as String,
          dateLabel: d['date']! as String,
          seatsLabel: d['seats']! as String,
        );
      },
    );
  }
}

class _DriverCarpoolRequestItem extends StatelessWidget {
  final String name;
  final String route;
  final String dateLabel;
  final String seatsLabel;

  const _DriverCarpoolRequestItem({
    super.key,
    required this.name,
    required this.route,
    required this.dateLabel,
    required this.seatsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.primary.withOpacity(0.15),
            child: Text(
              name[0].toUpperCase(),
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name • $route',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  seatsLabel,
                  style: const TextStyle(
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Demande de $name acceptée (mock, à connecter au backend).'),
                    ),
                  );
                },
                icon: Icon(Icons.check_circle_rounded,
                    color: Colors.green.shade600),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Demande de $name refusée (mock).'),
                    ),
                  );
                },
                icon: Icon(Icons.cancel_rounded,
                    color: Colors.red.shade400),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriverCarpoolCreateForm extends StatelessWidget {
  const _DriverCarpoolCreateForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Créer une annonce',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Départ (ville, quartier)',
              hintText: 'Ex : Ouagadougou, Ouaga 2000',
              prefixIcon: const Icon(Icons.location_on_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Destination',
              hintText: 'Ex : Bobo-Dioulasso, Abidjan…',
              prefixIcon: const Icon(Icons.flag_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Date / jour',
                    hintText: 'Ex : Vendredi, 12 janv',
                    prefixIcon: const Icon(Icons.event_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Heure de départ',
                    hintText: 'Ex : 06:00',
                    prefixIcon: const Icon(Icons.schedule_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Prix / place (XOF)',
                    prefixIcon:
                        const Icon(Icons.payments_rounded, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Places dispo',
                    prefixIcon:
                        const Icon(Icons.event_seat_rounded, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Détails (point de rencontre, bagages, etc.)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Annonce créée (mock). À connecter au backend plus tard.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Publier l’annonce'),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------- AUTRES CARTES CHAUFFEUR ----------

class _NextRidePreviewCard extends StatelessWidget {
  const _NextRidePreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.timer_rounded,
              color: cs.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prochaine course suggérée',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Ouaga centre → Ouaga 2000\nDemande fréquente dans ta zone.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Voir'),
          ),
        ],
      ),
    );
  }
}

class _DriverQualityCard extends StatelessWidget {
  const _DriverQualityCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.emoji_events_rounded, color: Colors.amber.shade700),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Ta note moyenne est de 4.9★.\nTu fais partie des meilleurs chauffeurs de ta zone.',
              style: TextStyle(
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {},
            child: const Text('Voir avis'),
          ),
        ],
      ),
    );
  }
}
