part of fasocar_app;

/// ---------------------------------------------------------------------------
/// MODULE COVOITURAGE – DONNÉES DE DÉMO (SIMPLE MOCK)
/// ---------------------------------------------------------------------------

final List<CarpoolAnnouncement> _demoCarpoolAnnouncements = [
  CarpoolAnnouncement(
    id: 'ca-001',
    driverId: 'driver-001',
    fromCity: 'Ouagadougou',
    toCity: 'Bobo-Dioulasso',
    departureDateTime: DateTime.now().add(
      const Duration(days: 1, hours: 8),
    ),
    pricePerSeatXof: 8000,
    totalSeats: 4,
    availableSeats: 2,
    scope: CarpoolScope.burkinaFaso,
    notes: 'Pause à Koudougou, bagages moyens acceptés.',
  ),
  CarpoolAnnouncement(
    id: 'ca-002',
    driverId: 'driver-002',
    fromCity: 'Ouagadougou',
    toCity: 'Koudougou',
    departureDateTime: DateTime.now().add(
      const Duration(hours: 18),
    ),
    pricePerSeatXof: 3000,
    totalSeats: 3,
    availableSeats: 1,
    scope: CarpoolScope.burkinaFaso,
    notes: 'Départ proche de la gare routière.',
  ),
  CarpoolAnnouncement(
    id: 'ca-003',
    driverId: 'driver-003',
    fromCity: 'Ouagadougou',
    toCity: 'Abidjan',
    departureDateTime: DateTime.now().add(
      const Duration(days: 3, hours: 6),
    ),
    pricePerSeatXof: 25000,
    totalSeats: 5,
    availableSeats: 4,
    scope: CarpoolScope.international,
    notes: 'Arrivée à Treichville. Carte d’identité ou passeport requis.',
  ),
];

/// ---------------------------------------------------------------------------
/// MODULE COVOITURAGE – PASSAGER
/// ---------------------------------------------------------------------------

class CarpoolPassengerScreen extends StatefulWidget {
  const CarpoolPassengerScreen({super.key});

  @override
  State<CarpoolPassengerScreen> createState() =>
      _CarpoolPassengerScreenState();
}

class _CarpoolPassengerScreenState extends State<CarpoolPassengerScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  List<CarpoolAnnouncement> _filteredAnnouncements() {
    final fromText = _fromController.text.trim().toLowerCase();
    final toText = _toController.text.trim().toLowerCase();

    final filtered = _demoCarpoolAnnouncements.where((a) {
      final fromOk =
          fromText.isEmpty || a.fromCity.toLowerCase().contains(fromText);
      final toOk = toText.isEmpty || a.toCity.toLowerCase().contains(toText);

      bool dateOk = true;
      if (_selectedDate != null) {
        final d = a.departureDateTime;
        dateOk = d.year == _selectedDate!.year &&
            d.month == _selectedDate!.month &&
            d.day == _selectedDate!.day;
      }

      return fromOk && toOk && dateOk;
    }).toList();

    filtered.sort(
      (a, b) => a.departureDateTime.compareTo(b.departureDateTime),
    );

    return filtered;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );

    if (result != null) {
      setState(() => _selectedDate = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final results = _filteredAnnouncements();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Covoiturage – Passager'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Rechercher un trajet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _fromController,
            decoration: InputDecoration(
              labelText: 'Départ',
              prefixIcon: const Icon(Icons.location_on_rounded, size: 18),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _toController,
            decoration: InputDecoration(
              labelText: 'Arrivée',
              prefixIcon: const Icon(Icons.flag_circle_rounded, size: 18),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: cs.outlineVariant.withOpacity(0.8),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.date_range_rounded, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedDate == null
                                ? 'Date (optionnelle)'
                                : '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        if (_selectedDate != null)
                          GestureDetector(
                            onTap: () {
                              setState(() => _selectedDate = null);
                            },
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            results.isEmpty
                ? 'Aucun trajet trouvé pour ces critères.'
                : 'Résultats (${results.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          if (results.isEmpty)
            const _CarpoolEmptyStateCard(
              title: 'Aucun covoiturage disponible',
              subtitle:
                  'Modifie tes critères ou reviens plus tard, de nouvelles annonces arrivent souvent.',
              icon: Icons.directions_car_rounded,
            )
          else
            ...results.map(
              (a) => _CarpoolAnnouncementTile(announcement: a),
            ),
        ],
      ),
    );
  }
}

class _CarpoolAnnouncementTile extends StatelessWidget {
  final CarpoolAnnouncement announcement;

  const _CarpoolAnnouncementTile({
    super.key,
    required this.announcement,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateLabel = _formatDateTimeWithDay(
      announcement.departureDateTime,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CarpoolAnnouncementDetailScreen(
              announcement: announcement,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.directions_car_filled_rounded,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${announcement.fromCity} → ${announcement.toCity}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    dateLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${announcement.pricePerSeatXof} XOF / place • '
                    '${announcement.availableSeats}/${announcement.totalSeats} places',
                    style: const TextStyle(
                      fontSize: 11,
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

class CarpoolAnnouncementDetailScreen extends StatelessWidget {
  final CarpoolAnnouncement announcement;

  const CarpoolAnnouncementDetailScreen({
    super.key,
    required this.announcement,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateLabel =
        _formatDateTimeWithDay(announcement.departureDateTime);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail covoiturage'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${announcement.fromCity} → ${announcement.toCity}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              dateLabel,
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.event_seat_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  '${announcement.availableSeats}/${announcement.totalSeats} places disponibles',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.payments_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  '${announcement.pricePerSeatXof} XOF / place',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.public_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  announcement.scope == CarpoolScope.burkinaFaso
                      ? 'Trajet national (Burkina Faso)'
                      : 'Trajet international',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (announcement.notes != null &&
                announcement.notes!.trim().isNotEmpty) ...[
              const Text(
                'Infos chauffeur',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                announcement.notes!,
                style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Pour la V1 : simple confirmation visuelle (mock)
                  showDialog<void>(
                    context: context,
                    builder: (_) {
                      return AlertDialog(
                        title: const Text('Réservation simulée'),
                        content: const Text(
                          'Ta demande de réservation a été envoyée au chauffeur (mock).',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                },
                icon: const Icon(
                  Icons.event_available_rounded,
                  size: 18,
                ),
                label: const Text('Réserver une place'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// MODULE COVOITURAGE – CHAUFFEUR (SIMPLE V1)
/// ---------------------------------------------------------------------------

class CarpoolDriverScreen extends StatelessWidget {
  const CarpoolDriverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myAnnouncements = _demoCarpoolAnnouncements
        .where((a) => a.driverId == 'driver-001')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Covoiturage – Chauffeur'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Mes annonces',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          if (myAnnouncements.isEmpty)
            const _CarpoolEmptyStateCard(
              title: 'Aucune annonce pour le moment',
              subtitle:
                  'Publie tes trajets réguliers (ex : Ouaga → Bobo) pour trouver des passagers.',
              icon: Icons.directions_car_rounded,
            )
          else
            ...myAnnouncements.map(
              (a) => _CarpoolAnnouncementTile(announcement: a),
            ),
          const SizedBox(height: 24),
          const Text(
            'Info',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dans une prochaine version, tu pourras publier de nouvelles annonces, '
            'gérer les demandes (pending/acceptée/refusée) et connecter ça au backend.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// PETIT ÉTAT VIDE RÉUTILISABLE (COVOITURAGE)
/// ---------------------------------------------------------------------------

class _CarpoolEmptyStateCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _CarpoolEmptyStateCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: cs.outlineVariant.withOpacity(0.6),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: cs.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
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
    );
  }
}
