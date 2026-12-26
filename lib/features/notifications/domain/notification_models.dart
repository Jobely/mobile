/// Ce que chacun peut couper sur son téléphone ; [code] : clé côté serveur.
enum NotificationCategory {
  hours('hours'),
  leave('leave'),
  payroll('pay'),
  team('team'),
  reminder('reminder');

  const NotificationCategory(this.code);

  final String code;
}

/// Événements connus de cette version de l'application.
enum NotificationKind {
  hoursToReview('hours.to_review', NotificationCategory.hours),
  hoursDisputed('hours.disputed', NotificationCategory.hours),
  hoursCorrectionRequested(
    'hours.correction_requested',
    NotificationCategory.hours,
  ),
  hoursEnteredForYou('hours.entered_for_you', NotificationCategory.hours),
  hoursChangedForYou('hours.changed_for_you', NotificationCategory.hours),
  leaveRequested('leave.requested', NotificationCategory.leave),
  leaveDeclared('leave.declared', NotificationCategory.leave),
  leaveWithdrawn('leave.withdrawn', NotificationCategory.leave),
  leaveApproved('leave.approved', NotificationCategory.leave),
  leaveRejected('leave.rejected', NotificationCategory.leave),
  leaveCancelled('leave.cancelled', NotificationCategory.leave),
  leaveEnteredForYou('leave.entered_for_you', NotificationCategory.leave),
  payPrepared('pay.prepared', NotificationCategory.payroll),
  payValidated('pay.validated', NotificationCategory.payroll),
  payPayout('pay.payout', NotificationCategory.payroll),
  managerChanged('team.manager_changed', NotificationCategory.team),
  memberAssigned('team.member_assigned', NotificationCategory.team),
  roleGranted('team.role_granted', NotificationCategory.team),
  invitationAccepted('team.invitation_accepted', NotificationCategory.team),
  dataRequested('team.data_requested', NotificationCategory.team),
  dataAnswered('team.data_answered', NotificationCategory.team),
  accountDeleted('team.account_deleted', NotificationCategory.team),
  remindHours('reminder.hours_missing', NotificationCategory.reminder),
  remindHoursReview('reminder.hours_to_review', NotificationCategory.reminder),
  remindLeaveReview('reminder.leave_to_review', NotificationCategory.reminder),
  remindMonth('reminder.month_to_close', NotificationCategory.reminder),
  newLogin('security.new_login', null),
  mfaRequired('security.mfa_required', null),
  mfaReset('security.mfa_reset', null),
  companyDeletionPlanned('company.deletion_planned', null),
  companyDeletionCancelled('company.deletion_cancelled', null);

  const NotificationKind(this.code, this.category);

  /// Identifiant côté serveur.
  final String code;

  /// `null` : sécurité du compte ou avenir de l'entreprise, impossible à couper.
  final NotificationCategory? category;

  static NotificationKind? fromCode(String code) {
    for (final NotificationKind k in values) {
      if (k.code == code) return k;
    }
    return null;
  }
}

/// Une notification ne contient jamais de montant, de motif ni de raison
/// d'absence : son texte est écrit ici, à partir de [kind].
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.createdAt,
    required this.isUnread,
    this.count = 1,
    this.personId,
    this.personName,
    this.subjectId,
    this.date,
    this.month,
    this.start,
    this.end,
    this.roleNames = const <String>[],
  });

  final String id;

  /// `null` : événement plus récent que cette version de l'application.
  final NotificationKind? kind;
  final DateTime createdAt;
  final bool isUnread;

  /// Événements regroupés.
  final int count;

  /// Personne concernée, si ce n'est pas l'utilisateur ; `null` aussi quand il
  /// y en a plusieurs.
  final String? personId;
  final String? personName;

  /// Déclaration, demande ou versement concerné (le dernier, si regroupés).
  final String? subjectId;
  final DateTime? date;
  final DateTime? month;
  final DateTime? start;
  final DateTime? end;

  /// Responsabilités confiées, nommées par le serveur dans la langue du
  /// téléphone.
  final List<String> roleNames;

  AppNotification asRead() => AppNotification(
    id: id,
    kind: kind,
    createdAt: createdAt,
    isUnread: false,
    count: count,
    personId: personId,
    personName: personName,
    subjectId: subjectId,
    date: date,
    month: month,
    start: start,
    end: end,
    roleNames: roleNames,
  );
}

/// Les plus récentes d'abord ; [nextCursor] est `null` à la fin de la liste.
class NotificationList {
  const NotificationList({
    required this.unread,
    required this.items,
    this.nextCursor,
  });

  /// Toutes les non lues, même celles qui ne sont pas encore affichées.
  final int unread;
  final List<AppNotification> items;
  final String? nextCursor;
}
