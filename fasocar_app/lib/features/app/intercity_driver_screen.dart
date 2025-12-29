import 'package:flutter/material.dart';

/// Écran pour que le chauffeur publie des trajets inter-ville / covoiturage.
/// Fonctionne exactement comme BlaBlaCar (version mock pour l'instant).
class IntercityDriverScreen extends StatefulWidget {
  final dynamic mode;
  final String userName;

  const IntercityDriverScreen({
    super.key,
    required this.mode,
    required this.userName,
  });

  @override
  State<IntercityDriverScreen> createState() => _IntercityDriverScreenState();
}

class _IntercityDriverScreenState extends State<IntercityDriverScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _fromCity;
  String? _toCity;
  DateTime? _date;
  TimeOfDay? _time;
  int _seats = 1;
  String? _pricePerSeat;
  String? _carInfo;
  String? _note;

  /// --- MOCK des trajets publiés (plus tard → SQLite ou API FastAPI)
  final List<_IntercityRide> _publishedRides = [];

  /// --- VILLES BURKINA
  static const List<String> _burkinaCities = [
    'Ouagadougou',
    'Bobo-Dioulasso',
    'Koudougou',
    'Ouahigouya',
    'Tenkodogo',
    'Fada N’Gourma',
    'Kaya',
    'Dori',
    'Gaoua',
    'Banfora',
  ];

  /// --- VILLES PAYS FRONTALIERS
  static const List<String> _borderCities = [
    'Abidjan (Côte d’Ivoire)',
    'Yamoussoukro (Côte d’Ivoire)',
    'Accra (Ghana)',
    'Tamale (Ghana)',
    'Lomé (Togo)',
    'Cotonou (Bénin)',
    'Niamey (Niger)',
    'Gao (Mali)',
    'Bamako (Mali)',
  ];

  /// Fusion pour dropdown
  List<String> get _allCities => [
        ..._burkinaCities,
        '—— Pays frontaliers ——',
        ..._borderCities,
      ];

  // ---------------------------------------------------------------------------
  // PICK DATE & TIME
  // ---------------------------------------------------------------------------

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 08, minute: 00),
    );
    if (picked != null) setState(() => _time = picked);
  }

  // ---------------------------------------------------------------------------
  // PUBLISH
  // ---------------------------------------------------------------------------

  void _publishRide() {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null || _time == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis une date + heure de départ')),
      );
      return;
    }

    _formKey.currentState!.save();

    final dateTime = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );

    final ride = _IntercityRide(
      fromCity: _fromCity!,
      toCity: _toCity!,
      dateTime: dateTime,
      seats: _seats,
      pricePerSeat: int.tryParse(_pricePerSeat ?? "0") ?? 0,
      carInfo: _carInfo,
      note: _note,
    );

    setState(() => _publishedRides.insert(0, ride));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Trajet publié (mock).")),
    );
  }

  // ---------------------------------------------------------------------------
  // UI PRINCIPALE
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDriver = widget.mode.toString().contains("driver");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inter-ville & Covoiturage chauffeur"),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            isDriver
                ? "Publie un trajet inter-ville ou international (style BlaBlaCar)."
                : "Cet écran est dédié aux chauffeurs.",
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          // FORMULAIRE
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outlineVariant.withOpacity(.5)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _CityDropdown(
                    label: "Ville de départ",
                    value: _fromCity,
                    cities: _allCities,
                    onChanged: (v) =>
                        setState(() => _fromCity = v == null || v.startsWith("——") ? null : v),
                  ),
                  const SizedBox(height: 10),
                  _CityDropdown(
                    label: "Ville d’arrivée",
                    value: _toCity,
                    cities: _allCities,
                    onChanged: (v) =>
                        setState(() => _toCity = v == null || v.startsWith("——") ? null : v),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _DateTimeButton(
                          label: "Date",
                          value: _date == null
                              ? "Sélectionner"
                              : "${_date!.day}/${_date!.month}/${_date!.year}",
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DateTimeButton(
                          label: "Heure",
                          value: _time == null
                              ? "Sélectionner"
                              : "${_time!.hour}h${_time!.minute.toString().padLeft(2, '0')}",
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _SeatsSelector(
                          seats: _seats,
                          onChanged: (v) => setState(() => _seats = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: "Prix / place (XOF)",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              v == null || v.isEmpty ? "Obligatoire" : null,
                          onSaved: (v) => _pricePerSeat = v,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Véhicule (ex : Toyota Corolla, blanche…) ",
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSaved: (v) => _carInfo = v,
                  ),

                  const SizedBox(height: 10),

                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Note / infos supplémentaires",
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    maxLines: 2,
                    onSaved: (v) => _note = v,
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _publishRide,
                      icon: const Icon(Icons.check_circle_rounded),
                      label: const Text("Publier le trajet"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          Text(
            "Trajets publiés",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),

          if (_publishedRides.isEmpty)
            const _EmptyStateCard(
              title: "Aucun trajet pour le moment",
              subtitle: "Publie un trajet pour qu’il s’affiche ici.",
              icon: Icons.route_rounded,
            )
          else
            ..._publishedRides.map((r) => _IntercityRideCard(ride: r)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MODELE TRAJET
// -----------------------------------------------------------------------------

class _IntercityRide {
  final String fromCity;
  final String toCity;
  final DateTime dateTime;
  final int seats;
  final int pricePerSeat;
  final String? carInfo;
  final String? note;

  _IntercityRide({
    required this.fromCity,
    required this.toCity,
    required this.dateTime,
    required this.seats,
    required this.pricePerSeat,
    this.carInfo,
    this.note,
  });
}

// -----------------------------------------------------------------------------
// UI COMPONENTS (DROPDOWN / DATE / SEATS / CARD)
// -----------------------------------------------------------------------------

class _CityDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> cities;
  final ValueChanged<String?> onChanged;

  const _CityDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.cities,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value != null && value!.startsWith("——") ? null : value,
      items: cities.map((c) {
        final disabled = c.startsWith("——");
        return DropdownMenuItem<String>(
          value: disabled ? null : c,
          enabled: !disabled,
          child: Text(
            c,
            style: TextStyle(
              fontSize: disabled ? 11 : 13,
              fontStyle: disabled ? FontStyle.italic : FontStyle.normal,
              color: disabled ? Colors.grey : Colors.black,
            ),
          ),
        );
      }).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      validator: (v) => v == null ? "Obligatoire" : null,
    );
  }
}

class _DateTimeButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTimeButton({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant.withOpacity(.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatsSelector extends StatelessWidget {
  final int seats;
  final ValueChanged<int> onChanged;

  const _SeatsSelector({
    super.key,
    required this.seats,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withOpacity(.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_seat, size: 18),
          const SizedBox(width: 8),
          const Text("Places"),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: seats > 1 ? () => onChanged(seats - 1) : null,
          ),
          Text(
            "$seats",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: seats < 6 ? () => onChanged(seats + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _IntercityRideCard extends StatelessWidget {
  final _IntercityRide ride;

  const _IntercityRideCard({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final d = ride.dateTime;
    final date =
        "${d.day}/${d.month} • ${d.hour}h${d.minute.toString().padLeft(2, '0')}";

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withOpacity(.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${ride.fromCity} → ${ride.toCity}",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            "${ride.pricePerSeat} XOF / place",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          if (ride.carInfo != null && ride.carInfo!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                ride.carInfo!,
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _EmptyStateCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withOpacity(.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: cs.primary, size: 40),
          const SizedBox(height: 12),
          Text(title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
