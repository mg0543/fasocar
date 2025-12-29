part of fasocar_app;

/// ---------------------------------------------------------------------------
/// WALLET (PORTEFEUILLE) & MESSAGES
/// Ce fichier contient :
/// - WalletScreen : écran portefeuille (passager / chauffeur)
/// - MessagesScreen : liste des conversations
/// - ChatDetailScreen : écran de discussion détaillée (mock connecté au repo)
/// ---------------------------------------------------------------------------

/// Détection du mode chauffeur à partir de l'enum AppMode.
bool _isDriverMode(AppMode mode) => mode == AppMode.driver;

/// ---------------------------------------------------------------------------
/// Helpers de formatage (dates / heures)
/// ---------------------------------------------------------------------------

String _formatConversationTime(DateTime dateTime) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final diffDays = today.difference(date).inDays;

  if (diffDays == 0) {
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  } else if (diffDays == 1) {
    return 'Hier';
  } else {
    final dd = dateTime.day.toString().padLeft(2, '0');
    final mm = dateTime.month.toString().padLeft(2, '0');
    return '$dd/$mm';
  }
}

String _formatDateTimeWithDay(DateTime dateTime) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final diffDays = today.difference(date).inDays;

  String dayLabel;
  if (diffDays == 0) {
    dayLabel = "Aujourd'hui";
  } else if (diffDays == 1) {
    dayLabel = 'Hier';
  } else {
    final dd = dateTime.day.toString().padLeft(2, '0');
    final mm = dateTime.month.toString().padLeft(2, '0');
    dayLabel = '$dd/$mm';
  }

  final hh = dateTime.hour.toString().padLeft(2, '0');
  final mm = dateTime.minute.toString().padLeft(2, '0');
  return '$dayLabel • $hh:$mm';
}

//
// -----------------------------------------------------------------------------
// WALLET
// -----------------------------------------------------------------------------

class WalletScreen extends StatelessWidget {
  /// Mode courant (passager / chauffeur) fourni par le shell.
  final AppMode mode;

  const WalletScreen({
    super.key,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDriver = _isDriverMode(mode);

    final repo = FasoCarDemoRepository.instance;
    final wallet = repo.getWalletSnapshotForMode(mode);
    final trips = repo.getTripHistoryForMode(mode);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          isDriver ? 'Portefeuille chauffeur' : 'Portefeuille passager',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isDriver
              ? 'Gère tes gains, retraits et historique de paiements.'
              : 'Recharge, suis tes paiements et ton solde.',
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        // Solde + mini stats
        _WalletBalanceCard(
          snapshot: wallet,
          isDriver: isDriver,
        ),

        const SizedBox(height: 12),

        // Actions principales
        Row(
          children: [
            Expanded(
              child: _WalletActionButton(
                icon: Icons.add_rounded,
                label: isDriver ? 'Ajouter compte' : 'Recharger',
                onTap: () {
                  // TODO: brancher au flux de paiement / ajout de compte
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Action mock : à brancher plus tard.'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _WalletActionButton(
                icon: Icons.arrow_downward_rounded,
                label: isDriver ? 'Retirer' : 'Demander remboursement',
                onTap: () {
                  // TODO: brancher au flux de retrait / remboursement
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Flux de retrait / remboursement à venir.'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Moyens de paiement / retrait
        _PaymentMethodsCard(isDriver: isDriver),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Dernières transactions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: ouvrir un écran d'historique complet
              },
              child: const Text(
                'Voir tout',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (wallet.recentTransactions.isEmpty)
          const _EmptyStateCard(
            title: 'Aucune transaction récente',
            subtitle:
                'Quand tu paieras des courses ou recevras des gains, ils apparaîtront ici.',
            icon: Icons.receipt_long_rounded,
          )
        else
          Column(
            children: wallet.recentTransactions
                .map((tx) => _TransactionItem(transaction: tx))
                .toList(),
          ),

        const SizedBox(height: 20),

        _RideHistorySection(
          trips: trips,
          isDriver: isDriver,
        ),
      ],
    );
  }
}

class _WalletBalanceCard extends StatefulWidget {
  final WalletSnapshot snapshot;
  final bool isDriver;

  const _WalletBalanceCard({
    super.key,
    required this.snapshot,
    required this.isDriver,
  });

  @override
  State<_WalletBalanceCard> createState() => _WalletBalanceCardState();
}

class _WalletBalanceCardState extends State<_WalletBalanceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final txs = widget.snapshot.recentTransactions;
    final totalIn = txs
        .where((t) => t.isCredit)
        .fold<MoneyXof>(0, (sum, t) => sum + t.amountXof);
    final totalOut = txs
        .where((t) => !t.isCredit)
        .fold<MoneyXof>(0, (sum, t) => sum + t.amountXof);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final begin = Alignment(-1 + 2 * t, -1);
            final end = Alignment(1 - 2 * t, 1);

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: begin,
                  end: end,
                  colors: [
                    cs.primary.withOpacity(0.95),
                    Colors.orange.shade700.withOpacity(0.95),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isDriver ? 'Solde gains' : 'Solde disponible',
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.snapshot.balanceXof.formattedXof,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: cs.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.isDriver
                        ? 'Gains en attente de retrait ou transfert.'
                        : 'Tu peux payer directement tes courses FasoCar.',
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onPrimary.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _WalletStatChip(
                        label: 'Reçus',
                        value: totalIn.formattedXof,
                      ),
                      const SizedBox(width: 8),
                      _WalletStatChip(
                        label: 'Dépensés',
                        value: totalOut.formattedXof,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WalletStatChip extends StatelessWidget {
  final String label;
  final String value;

  const _WalletStatChip({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label : ',
            style: TextStyle(
              fontSize: 11,
              color: cs.onPrimary.withOpacity(0.9),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _WalletActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  State<_WalletActionButton> createState() => _WalletActionButtonState();
}

class _WalletActionButtonState extends State<_WalletActionButton> {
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
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodsCard extends StatelessWidget {
  final bool isDriver;

  const _PaymentMethodsCard({super.key, required this.isDriver});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDriver ? 'Moyens de retrait' : 'Moyens de paiement',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const _PaymentMethodRow(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Orange Money',
            subtitle: 'Principal moyen pour recharger / retirer',
          ),
          const Divider(height: 16),
          const _PaymentMethodRow(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Moov Money',
            subtitle: 'Alternative pour certains clients',
          ),
          const Divider(height: 16),
          const _PaymentMethodRow(
            icon: Icons.credit_card_rounded,
            label: 'Carte bancaire (bientôt)',
            subtitle: 'Intégration CB/Paystack à venir',
            muted: true,
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool muted;

  const _PaymentMethodRow({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor =
        muted ? cs.onSurfaceVariant.withOpacity(0.7) : cs.onSurface;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(muted ? 0.05 : 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 20, color: cs.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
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
        if (!muted)
          Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: cs.primary.withOpacity(0.9),
          ),
      ],
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final WalletTransaction transaction;

  const _TransactionItem({
    super.key,
    required this.transaction,
  });

  IconData _iconForType() {
    switch (transaction.type) {
      case WalletTransactionType.ridePayment:
        return Icons.local_taxi_rounded;
      case WalletTransactionType.topUp:
        return Icons.arrow_downward_rounded;
      case WalletTransactionType.withdrawal:
        return Icons.arrow_upward_rounded;
      case WalletTransactionType.refund:
        return Icons.replay_rounded;
      case WalletTransactionType.adjustment:
        return Icons.tune_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final positive = transaction.isCredit;

    final baseAmount = transaction.amountXof.formattedXof;
    final amountLabel = positive ? '+ $baseAmount' : '- $baseAmount';
    final dateLabel = _formatDateTimeWithDay(transaction.createdAt);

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
              color: (positive ? Colors.green : Colors.redAccent)
                  .withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconForType(),
              size: 18,
              color: positive ? Colors.green : Colors.redAccent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  dateLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountLabel,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: positive ? Colors.green : Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _RideHistorySection extends StatelessWidget {
  final List<TripHistoryItem> trips;
  final bool isDriver;

  const _RideHistorySection({
    super.key,
    required this.trips,
    required this.isDriver,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (trips.isEmpty) {
      return const _EmptyStateCard(
        title: 'Aucun trajet récent',
        subtitle:
            'Quand tu utiliseras FasoCar, l’historique de tes trajets sera visible ici.',
        icon: Icons.history_rounded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isDriver
              ? 'Tes dernières courses (chauffeur)'
              : 'Tes derniers trajets',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...trips.map(
          (trip) => Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.history_rounded, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _formatDateTimeWithDay(trip.dateTime),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      trip.priceLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < trip.rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 12,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

//
// -----------------------------------------------------------------------------
// MESSAGES
// -----------------------------------------------------------------------------

enum _MessagesFilter { all, unread, support }

class MessagesScreen extends StatefulWidget {
  final AppMode mode;

  const MessagesScreen({
    super.key,
    required this.mode,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  _MessagesFilter _filter = _MessagesFilter.all;
  final TextEditingController _searchController = TextEditingController();

  late final FasoCarDemoRepository _repo;
  late final List<ConversationSummary> _allConversations;
  late final UserProfile _passengerProfile;
  late final UserProfile _driverProfile;

  bool get _isDriver => _isDriverMode(widget.mode);

  @override
  void initState() {
    super.initState();
    _repo = FasoCarDemoRepository.instance;
    _allConversations = _repo.getConversationsForMode(widget.mode);
    _passengerProfile = _repo.getUserProfileForMode(AppMode.passenger);
    _driverProfile = _repo.getUserProfileForMode(AppMode.driver);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _displayNameForConversation(ConversationSummary c) {
    if (c.participantIds.contains('support-fasocar')) {
      return 'Support FasoCar';
    }

    if (widget.mode == AppMode.passenger) {
      if (c.participantIds.contains(_driverProfile.id)) {
        return '${_driverProfile.displayName} (chauffeur)';
      }
      return 'Chauffeur FasoCar';
    } else {
      if (c.participantIds.contains(_passengerProfile.id)) {
        return '${_passengerProfile.displayName} (passager)';
      }
      return 'Passager FasoCar';
    }
  }

  bool _isSupportConversation(ConversationSummary c) {
    return c.participantIds.contains('support-fasocar');
  }

  List<ConversationSummary> _filteredConversations() {
    final query = _searchController.text.trim().toLowerCase();

    return _allConversations.where((c) {
      final name = _displayNameForConversation(c).toLowerCase();
      final lastBody = (c.lastMessage?.body ?? '').toLowerCase();
      final unread = c.unreadCount;
      final isSupport = _isSupportConversation(c);

      if (_filter == _MessagesFilter.unread && unread == 0) {
        return false;
      }
      if (_filter == _MessagesFilter.support && !isSupport) {
        return false;
      }

      if (query.isNotEmpty &&
          !name.contains(query) &&
          !lastBody.contains(query)) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = _filteredConversations();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Messages',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          _isDriver
              ? 'Discute avec tes passagers et le support.'
              : 'Discute avec tes chauffeurs et le support.',
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        // Recherche
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Rechercher un contact ou un trajet',
            prefixIcon: const Icon(Icons.search_rounded),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            isDense: true,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),

        // Filtres
        _MessagesFilterRow(
          filter: _filter,
          onChanged: (f) => setState(() => _filter = f),
        ),
        const SizedBox(height: 12),

        if (filtered.isEmpty)
          const _EmptyStateCard(
            title: 'Aucun message pour le moment',
            subtitle:
                'Quand tu auras des échanges avec tes chauffeurs, passagers ou le support, ils apparaîtront ici.',
            icon: Icons.chat_bubble_outline_rounded,
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final conv = filtered[index];
              final name = _displayNameForConversation(conv);
              final lastMessage = conv.lastMessage?.body ??
                  (_isSupportConversation(conv)
                      ? 'Discussion avec le support'
                      : 'Nouvelle conversation');
              final lastTime = conv.lastMessage != null
                  ? _formatConversationTime(conv.lastMessage!.sentAt)
                  : '';

              return _ConversationTile(
                conversationId: conv.id,
                name: name,
                lastMessage: lastMessage,
                time: lastTime,
                unreadCount: conv.unreadCount,
                isDriver: _isDriver,
                isSupport: _isSupportConversation(conv),
              );
            },
          ),
      ],
    );
  }
}

class _MessagesFilterRow extends StatelessWidget {
  final _MessagesFilter filter;
  final ValueChanged<_MessagesFilter> onChanged;

  const _MessagesFilterRow({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget chip(_MessagesFilter f, String label) {
      final selected = f == filter;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(f),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? cs.primary.withOpacity(0.12)
                  : cs.surfaceVariant.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color:
                    selected ? cs.primary : cs.outlineVariant.withOpacity(0.5),
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(_MessagesFilter.all, 'Tous'),
        chip(_MessagesFilter.unread, 'Non lus'),
        chip(_MessagesFilter.support, 'Support'),
      ],
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationId conversationId;
  final String name;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isDriver;
  final bool isSupport;

  const _ConversationTile({
    super.key,
    required this.conversationId,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.isDriver,
    required this.isSupport,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: cs.primary.withOpacity(0.15),
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(
            color: cs.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            time,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                unreadCount.toString(),
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onPrimary,
                ),
              ),
            ),
        ],
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              conversationId: conversationId,
              contactName: name,
              isDriver: isDriver,
              isSupport: isSupport,
            ),
          ),
        );
      },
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: cs.outlineVariant.withOpacity(0.6),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 32,
            color: cs.primary,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

//
// -----------------------------------------------------------------------------
// ÉCRAN DE CHAT DÉTAILLÉ (MOCK CONNECTÉ AU REPO)
// -----------------------------------------------------------------------------

class ChatDetailScreen extends StatefulWidget {
  final ConversationId conversationId;
  final String contactName;
  final bool isDriver;
  final bool isSupport;

  const ChatDetailScreen({
    super.key,
    required this.conversationId,
    required this.contactName,
    required this.isDriver,
    this.isSupport = false,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _LocalChatMessage {
  final String id;
  final bool isMine;
  final String body;
  final String timeLabel;

  const _LocalChatMessage({
    required this.id,
    required this.isMine,
    required this.body,
    required this.timeLabel,
  });
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  late final FasoCarDemoRepository _repo;
  late final UserProfile _currentUser;
  late List<_LocalChatMessage> _messages;

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _repo = FasoCarDemoRepository.instance;
    _currentUser = _repo.getUserProfileForMode(
      widget.isDriver ? AppMode.driver : AppMode.passenger,
    );

    final domainMessages =
        _repo.getMessagesForConversation(widget.conversationId);

    _messages = domainMessages
        .map(
          (m) => _LocalChatMessage(
            id: m.id,
            isMine: m.senderId == _currentUser.id,
            body: m.body,
            timeLabel: _formatConversationTime(m.sentAt),
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();

    setState(() {
      _messages.add(
        _LocalChatMessage(
          id: now.millisecondsSinceEpoch.toString(),
          isMine: true,
          body: text,
          timeLabel: _formatConversationTime(now),
        ),
      );
    });

    _inputController.clear();

    // Scroll vers le bas après l’envoi.
    Future.delayed(const Duration(milliseconds: 50), () {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final subtitle = widget.isSupport
        ? 'Support client FasoCar'
        : widget.isDriver
            ? 'Discussion avec ton passager'
            : 'Discussion avec ton chauffeur';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: cs.primary.withOpacity(0.15),
              child: Text(
                widget.contactName.isNotEmpty
                    ? widget.contactName[0].toUpperCase()
                    : '?',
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
                    widget.contactName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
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
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _ChatBubble(message: message);
              },
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      // Plus tard : pièces jointes (photo, capture d’écran, etc.)
                    },
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: 'Écrire un message...',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: Icon(
                      Icons.send_rounded,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _LocalChatMessage message;

  const _ChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isMine = message.isMine;

    final bg = isMine ? cs.primary : cs.surfaceVariant;
    final fg = isMine ? cs.onPrimary : cs.onSurface;

    final alignment =
        isMine ? Alignment.centerRight : Alignment.centerLeft;

    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft:
          isMine ? const Radius.circular(16) : const Radius.circular(4),
      bottomRight:
          isMine ? const Radius.circular(4) : const Radius.circular(16),
    );

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: borderRadius,
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.body,
              style: TextStyle(
                fontSize: 13,
                color: fg,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              message.timeLabel,
              style: TextStyle(
                fontSize: 10,
                color: fg.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
