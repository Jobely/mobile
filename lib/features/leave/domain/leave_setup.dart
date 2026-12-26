/// Soldes d'un collaborateur : somme de mouvements jamais modifiés.
class LeaveAccount {
  const LeaveAccount({
    required this.employeeId,
    required this.canAdjust,
    required this.balances,
    required this.movements,
  });

  final String employeeId;

  /// L'utilisateur connecté peut corriger ces soldes (décidé par le serveur).
  final bool canAdjust;
  final List<LeaveBalance> balances;

  /// Du plus récent au plus ancien.
  final List<LeaveMovement> movements;
}

class LeaveBalance {
  const LeaveBalance({
    required this.typeId,
    required this.name,
    required this.days,
    this.pendingDays = 0,
    this.daysPerMonth,
  });

  final String typeId;
  final String name;
  final double days;

  /// Réservés par les demandes en attente, pas encore retirés de [days].
  final double pendingDays;
  final double? daysPerMonth;
}

enum LeaveMovementType {
  credit,
  taken,
  adjustment,
  carryOver,
  expiry,
  reversal,

  /// Solde calculé au départ : mois au prorata, jours d'après le départ.
  departure,
}

class LeaveMovement {
  const LeaveMovement({
    required this.type,
    required this.typeName,
    required this.days,
    required this.date,
    this.reason,
    this.by,
  });

  final LeaveMovementType type;
  final String typeName;
  final double days;
  final DateTime date;
  final String? reason;
  final String? by;
}

class LeaveAdjustment {
  const LeaveAdjustment({
    required this.employeeId,
    required this.typeId,
    required this.days,
    required this.reason,
  });

  final String employeeId;
  final String typeId;
  final double days;
  final String reason;
}

/// Organisation choisie par l'entreprise. Jours : 1 = lundi … 7 = dimanche.
class LeaveSettings {
  const LeaveSettings({required this.workingDays, required this.types});

  final List<int> workingDays;
  final List<LeaveTypeRules> types;
}

/// Réglages d'un type d'absence. [id] est `null` avant sa création.
class LeaveTypeRules {
  const LeaveTypeRules({
    required this.name,
    required this.isPaid,
    required this.requiresBalance,
    required this.needsApproval,
    required this.blocksOverdraw,
    required this.isConfidential,
    this.id,
    this.daysPerMonth,
    this.maxDaysBack,
    this.isActive = true,
  });

  final String? id;
  final String name;
  final bool isPaid;
  final bool requiresBalance;

  /// `false` : simple déclaration, enregistrée sans accord.
  final bool needsApproval;

  /// Solde insuffisant : refuser au lieu d'avertir.
  final bool blocksOverdraw;

  /// Le chef d'équipe voit « absent », sans le type.
  final bool isConfidential;

  /// `null` : aucun crédit automatique.
  final double? daysPerMonth;

  /// 0 : à partir d'aujourd'hui ; `null` : sans limite.
  final int? maxDaysBack;
  final bool isActive;
}

class Holiday {
  const Holiday({
    required this.id,
    required this.date,
    required this.name,
    required this.halfDay,
  });

  final String id;
  final DateTime date;
  final String name;
  final bool halfDay;
}

/// Soldes d'un type d'absence au 31 décembre.
class YearEndType {
  const YearEndType({
    required this.id,
    required this.name,
    required this.ended,
    required this.members,
  });

  final String id;
  final String name;

  /// Année terminée et dernier mois crédité.
  final bool ended;
  final List<YearEndMember> members;
}

class YearEndMember {
  const YearEndMember({
    required this.id,
    required this.name,
    required this.days,
    required this.excess,
  });

  final String id;
  final String name;
  final double days;

  /// Jours au-delà du maximum demandé, calculés par le serveur.
  final double excess;
}

/// Décision de l'entreprise de ne pas tout reporter.
class CarryOverLimit {
  const CarryOverLimit({
    required this.year,
    required this.typeId,
    required this.keepDays,
    required this.employeeIds,
    required this.reason,
  });

  final int year;
  final String typeId;
  final double keepDays;
  final List<String> employeeIds;
  final String reason;
}
