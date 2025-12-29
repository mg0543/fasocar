part of fasocar_app;

/// ---------------------------------------------------------------------------
/// TYPE ALIASES (IDs, MONEY, ETC.)
/// ---------------------------------------------------------------------------

typedef UserId = String;
typedef RideId = String;
typedef CarpoolAnnouncementId = String;
typedef CarpoolRequestId = String;
typedef WalletTransactionId = String;
typedef ConversationId = String;
typedef MessageId = String;
typedef MoneyXof = int;

/// Petit helper pour formater une somme XOF proprement.
extension MoneyXofFormatting on MoneyXof {
  /// Exemple : 1500 -> "1 500 XOF"
  String get formattedXof {
    final raw = toString();
    if (raw.length <= 3) return '$raw XOF';

    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final remaining = raw.length - i;
      buffer.write(raw[i]);
      final posFromEnd = remaining - 1;
      if (posFromEnd > 0 && posFromEnd % 3 == 0) {
        buffer.write(' ');
      }
    }
    return '${buffer.toString()} XOF';
  }
}

/// ---------------------------------------------------------------------------
/// USER / PROFIL / VEHICULE
/// ---------------------------------------------------------------------------

/// Rôles possibles pour un utilisateur.
enum UserRole {
  passenger,
  driver,
  admin,
}

/// Informations de base sur un utilisateur.
class UserProfile {
  final UserId id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final int? age;

  /// Ex : {passenger, driver}
  final Set<UserRole> roles;

  /// Moyenne des notes (0.0 – 5.0)
  final double ratingAverage;

  /// Nombre total de trajets réalisés (passager + chauffeur)
  final int totalTrips;

  /// Info véhicule si la personne est chauffeur.
  final Vehicle? vehicle;

  /// Date de création du compte.
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    this.age,
    this.roles = const {UserRole.passenger},
    this.ratingAverage = 0.0,
    this.totalTrips = 0,
    this.vehicle,
    required this.createdAt,
  });

  /// Nom à afficher dans l’UI.
  String get displayName {
    final full = '$firstName $lastName'.trim();
    if (full.isEmpty) return 'Utilisateur';
    return full;
  }

  bool get isDriver => roles.contains(UserRole.driver);
  bool get isPassenger => roles.contains(UserRole.passenger);

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    int? age,
    Set<UserRole>? roles,
    double? ratingAverage,
    int? totalTrips,
    Vehicle? vehicle,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      age: age ?? this.age,
      roles: roles ?? this.roles,
      ratingAverage: ratingAverage ?? this.ratingAverage,
      totalTrips: totalTrips ?? this.totalTrips,
      vehicle: vehicle ?? this.vehicle,
      createdAt: createdAt,
    );
  }
}

/// Véhicule rattaché à un chauffeur.
class Vehicle {
  final String brand; // ex : Toyota
  final String model; // ex : Corolla
  final String color; // ex : Blanc
  final String plateNumber; // ex : 11 AB 1234
  final int seats; // places utilisables pour les passagers
  final int? year;

  const Vehicle({
    required this.brand,
    required this.model,
    required this.color,
    required this.plateNumber,
    required this.seats,
    this.year,
  });

  String get displayName => '$brand $model'.trim();

  Vehicle copyWith({
    String? brand,
    String? model,
    String? color,
    String? plateNumber,
    int? seats,
    int? year,
  }) {
    return Vehicle(
      brand: brand ?? this.brand,
      model: model ?? this.model,
      color: color ?? this.color,
      plateNumber: plateNumber ?? this.plateNumber,
      seats: seats ?? this.seats,
      year: year ?? this.year,
    );
  }
}

/// ---------------------------------------------------------------------------
/// LIEUX RÉCENTS / FAVORIS
/// ---------------------------------------------------------------------------

enum PlaceKind {
  home,
  work,
  school,
  other,
}

/// Lieu récent/favori sur l’écran d’accueil.
class RecentPlace {
  final String id;
  final PlaceKind kind;
  final String title;
  final String subtitle;

  const RecentPlace({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
  });

  RecentPlace copyWith({
    PlaceKind? kind,
    String? title,
    String? subtitle,
  }) {
    return RecentPlace(
      id: id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
    );
  }
}

/// ---------------------------------------------------------------------------
/// HISTORIQUE DE TRAJETS (VUE SIMPLIFIÉE)
/// ---------------------------------------------------------------------------

/// Item pour l’historique (aperçu + full sheet).
class TripHistoryItem {
  final RideId id;
  final String fromLabel; // ex : "Ouaga centre"
  final String toLabel; // ex : "Ouaga 2000"
  final DateTime dateTime;
  final MoneyXof priceXof;
  final int rating; // 0–5

  const TripHistoryItem({
    required this.id,
    required this.fromLabel,
    required this.toLabel,
    required this.dateTime,
    required this.priceXof,
    required this.rating,
  });

  /// "Ouaga centre → Ouaga 2000"
  String get title => '$fromLabel → $toLabel';

  /// Format simple "1 500 XOF" (formatage plus fin dans l’extension).
  String get priceLabel => priceXof.formattedXof;

  TripHistoryItem copyWith({
    String? fromLabel,
    String? toLabel,
    DateTime? dateTime,
    MoneyXof? priceXof,
    int? rating,
  }) {
    return TripHistoryItem(
      id: id,
      fromLabel: fromLabel ?? this.fromLabel,
      toLabel: toLabel ?? this.toLabel,
      dateTime: dateTime ?? this.dateTime,
      priceXof: priceXof ?? this.priceXof,
      rating: rating ?? this.rating,
    );
  }
}

/// ---------------------------------------------------------------------------
/// COURSE INSTANTANÉE (TYPE UBER / BOLT)
/// ---------------------------------------------------------------------------

/// Statut métier d’une course (plus métier que RidePhase qui est UI).
enum RideStatus {
  searching,
  driverAssigned,
  onTrip,
  finished,
  cancelled,
}

/// Modèle pour une course "classique" en ville / inter-ville.
class Ride {
  final RideId id;
  final UserId passengerId;
  final UserId? driverId;
  final RideCategory category; // En ville / inter-ville / covoiturage
  final RideStatus status;

  final String pickupAddress;
  final String dropoffAddress;

  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  final MoneyXof? priceXof;
  final double? distanceKm;
  final double? durationMinutes;

  const Ride({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.category,
    required this.status,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.priceXof,
    this.distanceKm,
    this.durationMinutes,
  });

  Ride copyWith({
    UserId? driverId,
    RideStatus? status,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    MoneyXof? priceXof,
    double? distanceKm,
    double? durationMinutes,
  }) {
    return Ride(
      id: id,
      passengerId: passengerId,
      driverId: driverId ?? this.driverId,
      category: category,
      status: status ?? this.status,
      pickupAddress: pickupAddress,
      dropoffAddress: dropoffAddress,
      createdAt: createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      priceXof: priceXof ?? this.priceXof,
      distanceKm: distanceKm ?? this.distanceKm,
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }
}

/// ---------------------------------------------------------------------------
/// COVOITURAGE (TYPE BLABLACAR)
/// ---------------------------------------------------------------------------

/// Covoiturage : interne Burkina ou international.
enum CarpoolScope {
  burkinaFaso,
  international,
}

/// Suggère des routes "populaires" pour la feuille de covoiturage passager.
class CarpoolRouteSuggestion {
  final String id;
  final String routeLabel; // ex : "Ouagadougou → Bobo-Dioulasso"
  final String subtitle; // ex : "Très demandé les vendredis & dimanches"
  final String priceFromLabel; // ex : "8 000 XOF"
  final String frequencyLabel; // ex : "Plusieurs trajets / semaine"
  final String? countryLabel; // ex : "Côte d’Ivoire" pour l’international
  final CarpoolScope scope;

  const CarpoolRouteSuggestion({
    required this.id,
    required this.routeLabel,
    required this.subtitle,
    required this.priceFromLabel,
    required this.frequencyLabel,
    this.countryLabel,
    required this.scope,
  });

  CarpoolRouteSuggestion copyWith({
    String? routeLabel,
    String? subtitle,
    String? priceFromLabel,
    String? frequencyLabel,
    String? countryLabel,
    CarpoolScope? scope,
  }) {
    return CarpoolRouteSuggestion(
      id: id,
      routeLabel: routeLabel ?? this.routeLabel,
      subtitle: subtitle ?? this.subtitle,
      priceFromLabel: priceFromLabel ?? this.priceFromLabel,
      frequencyLabel: frequencyLabel ?? this.frequencyLabel,
      countryLabel: countryLabel ?? this.countryLabel,
      scope: scope ?? this.scope,
    );
  }
}

/// Statut d’une demande de covoiturage.
enum CarpoolRequestStatus {
  pending,
  accepted,
  rejected,
  cancelled,
}

/// Annonce publiée par un chauffeur pour un covoiturage.
class CarpoolAnnouncement {
  final CarpoolAnnouncementId id;
  final UserId driverId;

  final String fromCity;
  final String toCity;

  /// Pour la démo, un seul objet DateTime. Plus tard : dates récurrentes, etc.
  final DateTime departureDateTime;

  final MoneyXof pricePerSeatXof;
  final int totalSeats;
  final int availableSeats;

  final CarpoolScope scope;
  final String? notes;

  const CarpoolAnnouncement({
    required this.id,
    required this.driverId,
    required this.fromCity,
    required this.toCity,
    required this.departureDateTime,
    required this.pricePerSeatXof,
    required this.totalSeats,
    required this.availableSeats,
    required this.scope,
    this.notes,
  });

  bool get isFull => availableSeats <= 0;

  CarpoolAnnouncement copyWith({
    DateTime? departureDateTime,
    MoneyXof? pricePerSeatXof,
    int? totalSeats,
    int? availableSeats,
    String? notes,
  }) {
    return CarpoolAnnouncement(
      id: id,
      driverId: driverId,
      fromCity: fromCity,
      toCity: toCity,
      departureDateTime: departureDateTime ?? this.departureDateTime,
      pricePerSeatXof: pricePerSeatXof ?? this.pricePerSeatXof,
      totalSeats: totalSeats ?? this.totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
      scope: scope,
      notes: notes ?? this.notes,
    );
  }
}

/// Demande d’un passager sur une annonce de covoiturage.
class CarpoolRequest {
  final CarpoolRequestId id;
  final CarpoolAnnouncementId announcementId;
  final UserId passengerId;
  final int requestedSeats;
  final CarpoolRequestStatus status;
  final DateTime createdAt;

  const CarpoolRequest({
    required this.id,
    required this.announcementId,
    required this.passengerId,
    required this.requestedSeats,
    required this.status,
    required this.createdAt,
  });

  CarpoolRequest copyWith({
    CarpoolRequestStatus? status,
  }) {
    return CarpoolRequest(
      id: id,
      announcementId: announcementId,
      passengerId: passengerId,
      requestedSeats: requestedSeats,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

/// ---------------------------------------------------------------------------
/// WALLET / PORTEFEUILLE
/// ---------------------------------------------------------------------------

enum WalletTransactionType {
  ridePayment,
  topUp,
  withdrawal,
  refund,
  adjustment,
}

/// Transaction dans le portefeuille.
class WalletTransaction {
  final WalletTransactionId id;
  final UserId userId;
  final WalletTransactionType type;
  final MoneyXof amountXof;

  /// true = crédit (argent qui rentre), false = débit.
  final bool isCredit;

  final String label; // ex : "Course Ouaga centre → Ouaga 2000"
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amountXof,
    required this.isCredit,
    required this.label,
    required this.createdAt,
  });

  WalletTransaction copyWith({
    WalletTransactionType? type,
    MoneyXof? amountXof,
    bool? isCredit,
    String? label,
    DateTime? createdAt,
  }) {
    return WalletTransaction(
      id: id,
      userId: userId,
      type: type ?? this.type,
      amountXof: amountXof ?? this.amountXof,
      isCredit: isCredit ?? this.isCredit,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Snapshot simple du portefeuille (utile pour l’onglet Portefeuille).
class WalletSnapshot {
  final UserId userId;
  final MoneyXof balanceXof;
  final List<WalletTransaction> recentTransactions;

  const WalletSnapshot({
    required this.userId,
    required this.balanceXof,
    required this.recentTransactions,
  });

  WalletSnapshot copyWith({
    MoneyXof? balanceXof,
    List<WalletTransaction>? recentTransactions,
  }) {
    return WalletSnapshot(
      userId: userId,
      balanceXof: balanceXof ?? this.balanceXof,
      recentTransactions: recentTransactions ?? this.recentTransactions,
    );
  }
}

/// ---------------------------------------------------------------------------
/// MESSAGERIE / CHAT
/// ---------------------------------------------------------------------------

/// Résumé d’une conversation (liste dans l’onglet Messages).
class ConversationSummary {
  final ConversationId id;
  final List<UserId> participantIds;
  final ChatMessage? lastMessage;
  final int unreadCount;

  const ConversationSummary({
    required this.id,
    required this.participantIds,
    required this.lastMessage,
    required this.unreadCount,
  });

  ConversationSummary copyWith({
    List<UserId>? participantIds,
    ChatMessage? lastMessage,
    int? unreadCount,
  }) {
    return ConversationSummary(
      id: id,
      participantIds: participantIds ?? this.participantIds,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

/// Message dans une conversation.
class ChatMessage {
  final MessageId id;
  final ConversationId conversationId;
  final UserId senderId;
  final String body;
  final DateTime sentAt;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.sentAt,
    required this.isRead,
  });

  ChatMessage copyWith({
    String? body,
    DateTime? sentAt,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      body: body ?? this.body,
      sentAt: sentAt ?? this.sentAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// ---------------------------------------------------------------------------
/// DEMO REPOSITORY (DONNÉES DE DÉMONSTRATION)
/// ---------------------------------------------------------------------------

/// Petit dépôt de données de démo pour alimenter l’UI
/// tant qu’il n’y a pas encore d’API / base de données réelle.
///
/// Tu pourras plus tard :
/// - soit remplacer ce repository par des appels HTTP,
/// - soit le faire implémenter une interface (abstract class) commune.
class FasoCarDemoRepository {
  FasoCarDemoRepository._internal() {
    _initDemoData();
  }

  /// Singleton simple pour la démo.
  static final FasoCarDemoRepository instance =
      FasoCarDemoRepository._internal();

  // Profils démo
  late final UserProfile _passengerUser;
  late final UserProfile _driverUser;

  // Wallet par mode
  late final WalletSnapshot _walletPassenger;
  late final WalletSnapshot _walletDriver;

  // Historique de trajets par mode
  late final List<TripHistoryItem> _tripHistoryPassenger;
  late final List<TripHistoryItem> _tripHistoryDriver;

  // Lieux & routes
  late final List<RecentPlace> _recentPlacesPassenger;
  late final List<RecentPlace> _recentPlacesDriver;
  late final List<CarpoolRouteSuggestion> _popularRoutes;

  // Conversations / messages par mode
  late final List<ConversationSummary> _conversationsPassenger;
  late final List<ConversationSummary> _conversationsDriver;
  late final Map<ConversationId, List<ChatMessage>> _messagesByConversation;

  void _initDemoData() {
    // -----------------------
    // PROFILS
    // -----------------------
    const UserId passengerId = 'user-passenger-001';
    const UserId driverId = 'user-driver-001';

    _passengerUser = UserProfile(
      id: passengerId,
      firstName: 'Miguel',
      lastName: 'Zongo',
      phone: '+226 70 00 00 00',
      email: 'miguel.zongo@example.com',
      age: 23,
      roles: const {UserRole.passenger},
      ratingAverage: 4.9,
      totalTrips: 80,
      vehicle: null,
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    );

    _driverUser = UserProfile(
      id: driverId,
      firstName: 'Issa',
      lastName: 'Kabore',
      phone: '+226 71 00 00 00',
      email: 'issa.kabore@example.com',
      age: 30,
      roles: const {UserRole.driver, UserRole.passenger},
      ratingAverage: 4.7,
      totalTrips: 220,
      vehicle: const Vehicle(
        brand: 'Toyota',
        model: 'Corolla',
        color: 'Blanc',
        plateNumber: '11 AB 1234',
        seats: 4,
        year: 2018,
      ),
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
    );

    final now = DateTime.now();

    // -----------------------
    // HISTORIQUE TRAJETS
    // -----------------------
    _tripHistoryPassenger = [
      TripHistoryItem(
        id: 'ride-p-001',
        fromLabel: 'Ouaga centre',
        toLabel: 'Ouaga 2000',
        dateTime: now.subtract(const Duration(days: 1, hours: 2)),
        priceXof: 1500,
        rating: 5,
      ),
      TripHistoryItem(
        id: 'ride-p-002',
        fromLabel: 'Patte d’Oie',
        toLabel: 'ZAD',
        dateTime: now.subtract(const Duration(days: 2, hours: 5)),
        priceXof: 1200,
        rating: 4,
      ),
      TripHistoryItem(
        id: 'ride-p-003',
        fromLabel: 'Gounghin',
        toLabel: 'SIAO',
        dateTime: now.subtract(const Duration(days: 3, hours: 8)),
        priceXof: 900,
        rating: 5,
      ),
    ];

    // Pour le chauffeur, mêmes trajets mais prix créditeur (gains).
    _tripHistoryDriver = [
      TripHistoryItem(
        id: 'ride-d-001',
        fromLabel: 'Ouaga centre',
        toLabel: 'Ouaga 2000',
        dateTime: now.subtract(const Duration(days: 1, hours: 2)),
        priceXof: 1500,
        rating: 5,
      ),
      TripHistoryItem(
        id: 'ride-d-002',
        fromLabel: 'Patte d’Oie',
        toLabel: 'ZAD',
        dateTime: now.subtract(const Duration(days: 2, hours: 5)),
        priceXof: 1200,
        rating: 5,
      ),
      TripHistoryItem(
        id: 'ride-d-003',
        fromLabel: 'Gounghin',
        toLabel: 'SIAO',
        dateTime: now.subtract(const Duration(days: 3, hours: 8)),
        priceXof: 900,
        rating: 4,
      ),
    ];

    // -----------------------
    // WALLET
    // -----------------------
    final txsPassenger = <WalletTransaction>[
      WalletTransaction(
        id: 'tx-p-001',
        userId: passengerId,
        type: WalletTransactionType.ridePayment,
        amountXof: 1500,
        isCredit: false,
        label: 'Course Ouaga centre → Ouaga 2000',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      WalletTransaction(
        id: 'tx-p-002',
        userId: passengerId,
        type: WalletTransactionType.topUp,
        amountXof: 5000,
        isCredit: true,
        label: 'Recharge Orange Money',
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
      ),
    ];

    final txsDriver = <WalletTransaction>[
      WalletTransaction(
        id: 'tx-d-001',
        userId: driverId,
        type: WalletTransactionType.ridePayment,
        amountXof: 1500,
        isCredit: true,
        label: 'Course Ouaga centre → Ouaga 2000',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      WalletTransaction(
        id: 'tx-d-002',
        userId: driverId,
        type: WalletTransactionType.withdrawal,
        amountXof: 5000,
        isCredit: false,
        label: 'Retrait Orange Money',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];

    _walletPassenger = WalletSnapshot(
      userId: passengerId,
      balanceXof: 3000,
      recentTransactions: txsPassenger,
    );

    _walletDriver = WalletSnapshot(
      userId: driverId,
      balanceXof: 7500,
      recentTransactions: txsDriver,
    );

    // -----------------------
    // LIEUX RÉCENTS / ROUTES
    // -----------------------
    _recentPlacesPassenger = const [
      RecentPlace(
        id: 'passenger-home',
        kind: PlaceKind.home,
        title: 'Maison',
        subtitle: 'Ouaga, Quartier 1200 Logements',
      ),
      RecentPlace(
        id: 'passenger-work',
        kind: PlaceKind.work,
        title: 'Travail',
        subtitle: 'Ouaga 2000, Zone administrative',
      ),
      RecentPlace(
        id: 'passenger-school',
        kind: PlaceKind.school,
        title: 'École',
        subtitle: 'Université / Institut à Ouagadougou',
      ),
    ];

    _recentPlacesDriver = const [
      RecentPlace(
        id: 'driver-home',
        kind: PlaceKind.home,
        title: 'Base chauffeur',
        subtitle: 'Ouaga, Tampouy',
      ),
      RecentPlace(
        id: 'driver-work',
        kind: PlaceKind.work,
        title: 'Zones fréquentes',
        subtitle: 'Ouaga centre, Ouaga 2000',
      ),
    ];

    _popularRoutes = const [
      CarpoolRouteSuggestion(
        id: 'route-001',
        routeLabel: 'Ouagadougou → Bobo-Dioulasso',
        subtitle: 'Très demandé les vendredis & dimanches',
        priceFromLabel: '8 000 XOF',
        frequencyLabel: 'Plusieurs trajets / semaine',
        scope: CarpoolScope.burkinaFaso,
      ),
      CarpoolRouteSuggestion(
        id: 'route-002',
        routeLabel: 'Ouagadougou → Koudougou',
        subtitle: 'Beaucoup d’allers-retours étudiants / travail',
        priceFromLabel: '3 000 XOF',
        frequencyLabel: 'Quotidien (heures de pointe)',
        scope: CarpoolScope.burkinaFaso,
      ),
      CarpoolRouteSuggestion(
        id: 'route-003',
        routeLabel: 'Ouagadougou → Abidjan',
        subtitle: 'Trajets internationaux réguliers',
        priceFromLabel: '25 000 XOF',
        frequencyLabel: 'Plusieurs fois / mois',
        countryLabel: 'Côte d’Ivoire',
        scope: CarpoolScope.international,
      ),
    ];

    // -----------------------
    // CONVERSATIONS & MESSAGES
    // -----------------------
    const ConversationId convPassenger = 'conv-passenger-001';
    const ConversationId convSupportPassenger = 'conv-passenger-support-001';
    const ConversationId convDriver = 'conv-driver-001';
    const ConversationId convSupportDriver = 'conv-driver-support-001';

    final msgPassengerLast = ChatMessage(
      id: 'msg-p-last',
      conversationId: convPassenger,
      senderId: driverId,
      body: 'Merci pour la course 🙏',
      sentAt: now.subtract(const Duration(minutes: 10)),
      isRead: false,
    );

    final msgSupportPassengerLast = ChatMessage(
      id: 'msg-p-support-last',
      conversationId: convSupportPassenger,
      senderId: 'support-fasocar',
      body: 'Nous avons bien reçu votre message.',
      sentAt: now.subtract(const Duration(hours: 5)),
      isRead: true,
    );

    final msgDriverLast = ChatMessage(
      id: 'msg-d-last',
      conversationId: convDriver,
      senderId: passengerId,
      body: 'Merci pour la course 🙏',
      sentAt: now.subtract(const Duration(minutes: 12)),
      isRead: true,
    );

    final msgSupportDriverLast = ChatMessage(
      id: 'msg-d-support-last',
      conversationId: convSupportDriver,
      senderId: 'support-fasocar',
      body: 'Nous avons bien reçu votre message.',
      sentAt: now.subtract(const Duration(hours: 3)),
      isRead: true,
    );

    _conversationsPassenger = [
      ConversationSummary(
        id: convPassenger,
        participantIds: const [passengerId, driverId],
        lastMessage: msgPassengerLast,
        unreadCount: 2,
      ),
      ConversationSummary(
        id: convSupportPassenger,
        participantIds: const [passengerId, 'support-fasocar'],
        lastMessage: msgSupportPassengerLast,
        unreadCount: 0,
      ),
    ];

    _conversationsDriver = [
      ConversationSummary(
        id: convDriver,
        participantIds: const [driverId, passengerId],
        lastMessage: msgDriverLast,
        unreadCount: 0,
      ),
      ConversationSummary(
        id: convSupportDriver,
        participantIds: const [driverId, 'support-fasocar'],
        lastMessage: msgSupportDriverLast,
        unreadCount: 1,
      ),
    ];

    _messagesByConversation = {
      convPassenger: [
        ChatMessage(
          id: 'msg-p-1',
          conversationId: convPassenger,
          senderId: passengerId,
          body: 'Bonjour, vous arrivez dans combien de temps ?',
          sentAt: now.subtract(const Duration(minutes: 15)),
          isRead: true,
        ),
        ChatMessage(
          id: 'msg-p-2',
          conversationId: convPassenger,
          senderId: driverId,
          body: 'J’arrive dans 3 minutes.',
          sentAt: now.subtract(const Duration(minutes: 13)),
          isRead: true,
        ),
        msgPassengerLast,
      ],
      convSupportPassenger: [
        ChatMessage(
          id: 'msg-p-s-1',
          conversationId: convSupportPassenger,
          senderId: passengerId,
          body: 'Bonjour, j’ai un souci avec un paiement.',
          sentAt: now.subtract(const Duration(hours: 6)),
          isRead: true,
        ),
        msgSupportPassengerLast,
      ],
      convDriver: [
        ChatMessage(
          id: 'msg-d-1',
          conversationId: convDriver,
          senderId: passengerId,
          body: 'Bonjour, je suis au point de rencontre.',
          sentAt: now.subtract(const Duration(minutes: 16)),
          isRead: true,
        ),
        msgDriverLast,
      ],
      convSupportDriver: [
        ChatMessage(
          id: 'msg-d-s-1',
          conversationId: convSupportDriver,
          senderId: driverId,
          body: 'Bonjour, j’ai un souci pour retirer mes gains.',
          sentAt: now.subtract(const Duration(hours: 4)),
          isRead: true,
        ),
        msgSupportDriverLast,
      ],
    };
  }

  // -------------------------------------------------------------------------
  // API PUBLIQUE
  // -------------------------------------------------------------------------

  /// Profil de l’utilisateur courant de la démo (par défaut : passager).
  UserProfile getCurrentUser() => _passengerUser;

  /// Profil en fonction du mode.
  UserProfile getUserProfileForMode(AppMode mode) {
    return mode == AppMode.passenger ? _passengerUser : _driverUser;
  }

  /// Snapshot du portefeuille (par défaut passager).
  WalletSnapshot getWalletSnapshot() => _walletPassenger;

  /// Snapshot du portefeuille en fonction du mode.
  WalletSnapshot getWalletSnapshotForMode(AppMode mode) {
    return mode == AppMode.passenger ? _walletPassenger : _walletDriver;
  }

  /// Historique des trajets (par défaut passager).
  List<TripHistoryItem> getTripHistory() =>
      List.unmodifiable(_tripHistoryPassenger);

  /// Historique des trajets en fonction du mode.
  List<TripHistoryItem> getTripHistoryForMode(AppMode mode) {
    return List.unmodifiable(
      mode == AppMode.passenger
          ? _tripHistoryPassenger
          : _tripHistoryDriver,
    );
  }

  /// Lieux récents / favoris pour l’écran d’accueil (par défaut passager).
  List<RecentPlace> getRecentPlaces() =>
      List.unmodifiable(_recentPlacesPassenger);

  /// Lieux récents / favoris selon le mode.
  List<RecentPlace> getRecentPlacesForMode(AppMode mode) {
    return List.unmodifiable(
      mode == AppMode.passenger
          ? _recentPlacesPassenger
          : _recentPlacesDriver,
    );
  }

  /// Routes populaires de covoiturage.
  List<CarpoolRouteSuggestion> getPopularRoutes({CarpoolScope? scope}) {
    if (scope == null) {
      return List.unmodifiable(_popularRoutes);
    }
    return List.unmodifiable(
      _popularRoutes.where((r) => r.scope == scope),
    );
  }

  /// Conversations (résumés) pour l’onglet Messages (par défaut passager).
  List<ConversationSummary> getConversations() =>
      List.unmodifiable(_conversationsPassenger);

  /// Conversations (résumés) pour l’onglet Messages selon le mode.
  List<ConversationSummary> getConversationsForMode(AppMode mode) {
    return List.unmodifiable(
      mode == AppMode.passenger
          ? _conversationsPassenger
          : _conversationsDriver,
    );
  }

  /// Messages d’une conversation donnée.
  List<ChatMessage> getMessagesForConversation(ConversationId id) {
    return List.unmodifiable(_messagesByConversation[id] ?? const []);
  }
}
