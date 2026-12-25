import 'package:jobely/core/errors/app_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/dev/demo/demo_base.dart';
import 'package:jobely/features/assistant/domain/assistant_repository.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';
import 'package:jobely/features/attendance/domain/attendance_repository.dart';
import 'package:jobely/features/attendance/domain/month_summary.dart';
import 'package:jobely/features/audit/domain/audit_models.dart';
import 'package:jobely/features/audit/domain/audit_repository.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/domain/billing_repository.dart';
import 'package:jobely/features/home/domain/home_models.dart';
import 'package:jobely/features/home/domain/home_repository.dart';
import 'package:jobely/features/leave/domain/leave_models.dart';
import 'package:jobely/features/leave/domain/leave_repository.dart';
import 'package:jobely/features/leave/domain/leave_setup.dart';
import 'package:jobely/features/notifications/domain/notification_models.dart';
import 'package:jobely/features/notifications/domain/notification_repository.dart';
import 'package:jobely/features/payroll/domain/payroll_models.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';
import 'package:jobely/features/profile/domain/profile_models.dart';
import 'package:jobely/features/profile/domain/profile_repository.dart';
import 'package:jobely/features/roles/domain/role_models.dart';
import 'package:jobely/features/roles/domain/role_repository.dart';
import 'package:jobely/features/subscriptions/domain/subscription_models.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/domain/team_repository.dart';

class DemoAttendanceRepository extends DemoBase
    implements AttendanceRepository {
  DemoAttendanceRepository(super.ref);

  static int _id = 100;

  late final List<TimesheetEntry> _entries = <TimesheetEntry>[
    TimesheetEntry(
      id: 'e1',
      date: DemoBase.monday,
      start: const LocalTime(8, 30),
      end: const LocalTime(17, 0),
      breakMinutes: 60,
      durationMinutes: 450,
      status: TimesheetStatus.confirmed,
    ),
    TimesheetEntry(
      id: 'e-disputed',
      date: DemoBase.monday.add(const Duration(days: 1)),
      start: const LocalTime(8, 30),
      end: const LocalTime(18, 30),
      breakMinutes: 30,
      durationMinutes: 570,
      status: TimesheetStatus.disputed,
      editable: true,
    ),
    TimesheetEntry(
      id: 'e3',
      date: DemoBase.monday.add(const Duration(days: 2)),
      start: const LocalTime(9, 0),
      end: const LocalTime(17, 30),
      breakMinutes: 45,
      durationMinutes: 465,
      status: TimesheetStatus.submitted,
      editable: true,
    ),
  ];

  @override
  Future<WeekHours> loadWeek(DateTime weekStart, {String? employeeId}) =>
      simulate(() {
        final bool current = weekStart == DemoBase.monday;
        final List<TimesheetEntry> list = (current && !settings.emptyData)
            ? List<TimesheetEntry>.of(_entries)
            : <TimesheetEntry>[];
        return WeekHours(
          weekStart: weekStart,
          weekEnd: weekStart.add(const Duration(days: 6)),
          declaredMinutes: list.fold<int>(
            0,
            (int sum, TimesheetEntry e) => sum + e.durationMinutes,
          ),
          entries: list,
        );
      });

  @override
  Future<TimesheetEntry> submit(TimesheetDraft draft, {OnBehalf? onBehalf}) =>
      simulate(() {
        final TimesheetEntry entry = TimesheetEntry(
          id: 'e${_id++}',
          date: draft.date,
          start: draft.start,
          end: draft.end,
          endsNextDay: draft.endsNextDay,
          breakMinutes: draft.breakMinutes,
          durationMinutes: draft.estimatedMinutes,
          status: TimesheetStatus.submitted,
          editable: true,
          project: draft.project,
          comment: draft.comment,
        );
        if (!draft.date.isBefore(DemoBase.monday)) _entries.add(entry);
        return entry;
      });

  @override
  Future<TimesheetDetails> loadEntry(String entryId) => simulate(() {
    final TimesheetEntry e = _entries.firstWhere(
      (TimesheetEntry e) => e.id == entryId,
    );
    return TimesheetDetails(
      entry: e,
      employeeId: 'm1',
      employeeName: 'Amina Koffi',
      history: <TimesheetEvent>[
        TimesheetEvent(
          type: TimesheetEventType.submitted,
          at: e.date.add(const Duration(hours: 18)),
          by: 'Amina Koffi',
          date: e.date,
          start: e.start,
          end: e.end,
          endsNextDay: e.endsNextDay,
          durationMinutes: e.durationMinutes,
        ),
        if (e.status == TimesheetStatus.disputed)
          TimesheetEvent(
            type: TimesheetEventType.disputed,
            at: e.date.add(const Duration(hours: 34)),
            by: 'Marc Dupont',
            comment: "L'heure de fin semble erronée : le badge indique une sortie à 17 h 30.",
            date: e.date,
            start: e.start,
            end: e.end,
            endsNextDay: e.endsNextDay,
            durationMinutes: e.durationMinutes,
          ),
      ],
    );
  });

  void _replace(TimesheetEntry old, TimesheetDraft d, {bool cancel = false}) {
    _entries[_entries.indexWhere(
      (TimesheetEntry e) => e.id == old.id,
    )] = TimesheetEntry(
      id: old.id,
      date: d.date,
      start: d.start,
      end: d.end,
      endsNextDay: d.endsNextDay,
      breakMinutes: d.breakMinutes,
      durationMinutes: cancel ? 0 : d.estimatedMinutes,
      status: old.status,
      cancelled: cancel,
      version: old.version + 1,
      editable: true,
      project: d.project,
      comment: d.comment,
    );
  }

  @override
  Future<void> correct(
    TimesheetEntry entry,
    TimesheetDraft draft, {
    String? reason,
  }) => simulate(() => _replace(entry, draft));

  @override
  Future<void> cancel(TimesheetEntry entry, {required String reason}) =>
      simulate(
        () => _replace(
          entry,
          TimesheetDraft(
            date: entry.date,
            start: entry.start,
            end: entry.end,
            breakMinutes: entry.breakMinutes,
          ),
          cancel: true,
        ),
      );

  void _setStatus(TimesheetEntry e, TimesheetStatus status) {
    _entries[_entries.indexWhere(
      (TimesheetEntry x) => x.id == e.id,
    )] = TimesheetEntry(
      id: e.id,
      date: e.date,
      start: e.start,
      end: e.end,
      endsNextDay: e.endsNextDay,
      breakMinutes: e.breakMinutes,
      durationMinutes: e.durationMinutes,
      status: status,
      editable: status == TimesheetStatus.submitted,
    );
  }

  @override
  Future<void> maintain(TimesheetEntry entry, {required String reason}) =>
      simulate(() => _setStatus(entry, TimesheetStatus.submitted));

  // Contrôle d'équipe : liste fictive, sans effet.
  @override
  Future<void> confirm(TimesheetEntry entry) =>
      simulate(() => ref.read(demoReviewedProvider).add(entry.id));

  @override
  Future<void> sendBack(
    TimesheetEntry entry, {
    required SendBackKind kind,
    required String reason,
  }) => simulate(() => ref.read(demoReviewedProvider).add(entry.id));

  @override
  Future<HoursTodo> loadTodo() => simulate(
    () => const HoursTodo(
      toReview: 0,
      toAnswer: <({String id, DateTime date})>[],
    ),
  );

  // Clôture : non simulée, aucun profil de démo n'en a la permission.
  @override
  Future<MonthSummary> loadMonth(DateTime month) => notConfigured();

  @override
  Future<WeekHours> loadMemberMonth(DateTime month, String employeeId) =>
      notConfigured();

  @override
  Future<void> closeMonth(DateTime month) => notConfigured();

  @override
  Future<void> reopenMonth(DateTime month, {required String reason}) =>
      notConfigured();
}

/// Déclarations d'équipe déjà traitées pendant la démonstration.
final Provider<Set<String>> demoReviewedProvider = Provider<Set<String>>(
  (Ref ref) => <String>{},
);

class DemoLeaveRepository extends DemoBase implements LeaveRepository {
  DemoLeaveRepository(super.ref);

  final List<LeaveMovement> _movements = <LeaveMovement>[
    LeaveMovement(
      type: LeaveMovementType.adjustment,
      typeName: 'Congé payé',
      days: 12,
      date: DemoBase.today.subtract(const Duration(days: 60)),
      reason: 'Solde de départ',
      by: 'Nadia Bello',
    ),
  ];
  List<int> _workingDays = <int>[1, 2, 3, 4, 5, 6];
  final List<LeaveTypeRules> _types = <LeaveTypeRules>[
    const LeaveTypeRules(
      id: 'paid',
      name: 'Congé payé',
      isPaid: true,
      requiresBalance: true,
      needsApproval: true,
      blocksOverdraw: false,
      isConfidential: true,
      daysPerMonth: 2.5,
      maxDaysBack: 0,
    ),
    const LeaveTypeRules(
      id: 'sick',
      name: 'Maladie',
      isPaid: true,
      requiresBalance: false,
      needsApproval: false,
      blocksOverdraw: false,
      isConfidential: true,
      maxDaysBack: 31,
    ),
  ];
  final List<Holiday> _holidays = <Holiday>[];

  @override
  Future<LeaveAccount> loadAccount({String? employeeId}) => simulate(
    () => LeaveAccount(
      employeeId: employeeId ?? 'm1',
      canAdjust: employeeId != null,
      balances: <LeaveBalance>[
        LeaveBalance(
          typeId: 'paid',
          name: 'Congé payé',
          days: _movements.fold(
            0,
            (double sum, LeaveMovement m) => sum + m.days,
          ),
          daysPerMonth: 2.5,
        ),
      ],
      movements: List<LeaveMovement>.of(_movements),
    ),
  );

  @override
  Future<void> adjustBalance(LeaveAdjustment adjustment) => simulate(
    () => _movements.insert(
      0,
      LeaveMovement(
        type: LeaveMovementType.adjustment,
        typeName: 'Congé payé',
        days: adjustment.days,
        date: DemoBase.today,
        reason: adjustment.reason,
      ),
    ),
  );

  @override
  Future<LeaveSettings> loadSettings() => simulate(
    () => LeaveSettings(
      workingDays: _workingDays,
      types: List<LeaveTypeRules>.of(_types),
    ),
  );

  @override
  Future<void> saveWorkingDays(List<int> days) =>
      simulate(() => _workingDays = days);

  @override
  Future<void> createType(LeaveTypeRules rules) =>
      simulate(() => _types.add(_withId(rules, 't${_types.length}')));

  @override
  Future<void> updateType(LeaveTypeRules before, LeaveTypeRules after) =>
      simulate(
        () =>
            _types[_types.indexWhere((LeaveTypeRules t) => t.id == before.id)] =
                after,
      );

  static LeaveTypeRules _withId(LeaveTypeRules t, String id) => LeaveTypeRules(
    id: id,
    name: t.name,
    isPaid: t.isPaid,
    requiresBalance: t.requiresBalance,
    needsApproval: t.needsApproval,
    blocksOverdraw: t.blocksOverdraw,
    isConfidential: t.isConfidential,
    daysPerMonth: t.daysPerMonth,
    maxDaysBack: t.maxDaysBack,
  );

  @override
  Future<List<Holiday>> loadHolidays(int year) => simulate(
    () => <Holiday>[
      for (final Holiday h in _holidays)
        if (h.date.year == year) h,
    ],
  );

  @override
  Future<void> addHoliday({
    required DateTime date,
    required String name,
    required bool halfDay,
  }) => simulate(
    () => _holidays.add(
      Holiday(
        id: '${date.toIso8601String()}$name',
        date: date,
        name: name,
        halfDay: halfDay,
      ),
    ),
  );

  @override
  Future<void> removeHoliday(String id) =>
      simulate(() => _holidays.removeWhere((Holiday h) => h.id == id));

  late final List<LeaveRequest> _requests = <LeaveRequest>[
    LeaveRequest(
      id: 'l1',
      typeLabel: 'Congé payé',
      start: DemoBase.today.add(const Duration(days: 30)),
      end: DemoBase.today.add(const Duration(days: 34)),
      days: 5,
      status: LeaveStatus.pending,
    ),
    LeaveRequest(
      id: 'l2',
      typeLabel: 'Congé payé',
      start: DemoBase.today.subtract(const Duration(days: 60)),
      end: DemoBase.today.subtract(const Duration(days: 58)),
      days: 3,
      status: LeaveStatus.approved,
    ),
    LeaveRequest(
      id: 'l3',
      typeLabel: 'Congé sans solde',
      start: DemoBase.today.subtract(const Duration(days: 120)),
      end: DemoBase.today.subtract(const Duration(days: 120)),
      days: 1,
      status: LeaveStatus.rejected,
    ),
  ];

  late final List<LeaveApproval> _approvals = <LeaveApproval>[
    LeaveApproval(
      id: 'a1',
      employeeName: 'Sara Mensah',
      start: DemoBase.today.add(const Duration(days: 14)),
      end: DemoBase.today.add(const Duration(days: 18)),
      days: 5,
      conflictNote:
          'Amina K. est déjà absente sur une partie de cette période.',
    ),
    LeaveApproval(
      id: 'a2',
      employeeName: 'Paul Adjei',
      start: DemoBase.today.add(const Duration(days: 40)),
      end: DemoBase.today.add(const Duration(days: 41)),
      days: 2,
    ),
  ];

  @override
  Future<LeaveOverview> loadOverview() => simulate(
    () => LeaveOverview(
      requests: settings.emptyData
          ? const <LeaveRequest>[]
          : List<LeaveRequest>.of(_requests),
      teamAbsences: <TeamAbsence>[
        TeamAbsence(
          name: 'Sara Mensah',
          start: DemoBase.today.add(const Duration(days: 3)),
          end: DemoBase.today.add(const Duration(days: 5)),
        ),
      ],
    ),
  );

  @override
  Future<List<LeaveType>> loadTypes() => simulate(
    () => const <LeaveType>[
      LeaveType(id: 'paid', label: 'Congé payé'),
      LeaveType(id: 'unpaid', label: 'Congé sans solde'),
      LeaveType(id: 'sick', label: 'Maladie'),
    ],
  );

  @override
  Future<LeavePreview> preview(LeaveRequestDraft draft) => simulate(() {
    final int days = draft.end.difference(draft.start).inDays + 1;
    return LeavePreview(
      days: days,
      balanceBeforeDays: 12,
      balanceAfterDays: 12 - days,
      chain: const <ApprovalStep>[
        ApprovalStep(
          label: "Chef d'équipe",
          status: ApprovalStepStatus.pending,
        ),
        ApprovalStep(
          label: 'Responsable RH',
          status: ApprovalStepStatus.upcoming,
        ),
      ],
    );
  });

  @override
  Future<void> submit(LeaveRequestDraft draft) => simulate(() {
    _requests.insert(
      0,
      LeaveRequest(
        id: 'l${_requests.length + 1}',
        typeLabel: 'Congé payé',
        start: draft.start,
        end: draft.end,
        days: draft.end.difference(draft.start).inDays + 1,
        status: LeaveStatus.pending,
      ),
    );
  });

  @override
  Future<List<LeaveApproval>> loadApprovals() => simulate(
    () => settings.emptyData
        ? const <LeaveApproval>[]
        : List<LeaveApproval>.of(_approvals),
    permission: 'leave.review',
  );

  @override
  Future<void> decide({
    required String requestId,
    required bool approve,
    String? reason,
  }) => simulate(
    () => _approvals.removeWhere((LeaveApproval a) => a.id == requestId),
  );
}

class DemoPayrollRepository extends DemoBase implements PayrollRepository {
  DemoPayrollRepository(super.ref);

  static DateTime _month(int back) {
    final DateTime n = DemoBase.today;
    return DateTime(n.year, n.month - back);
  }

  @override
  Future<PayrollEstimate> loadEstimate() => simulate(
    () => PayrollEstimate(
      month: _month(0),
      estimatedAmount: const Money(minorUnits: 214000, currency: 'EUR'),
      validatedMinutes: 118 * 60,
      pendingMinutes: 9 * 60 + 30,
      payMode: PayMode.hourly,
      history: <PayrollHistoryItem>[
        PayrollHistoryItem(month: _month(1), paid: true),
        PayrollHistoryItem(month: _month(2), paid: true),
        PayrollHistoryItem(month: _month(3), paid: true),
      ],
    ),
    permission: 'payroll.view',
  );

  @override
  Future<List<Payslip>> loadPayslips() => simulate(
    () => settings.emptyData
        ? const <Payslip>[]
        : <Payslip>[
            Payslip(
              id: 'p0',
              month: _month(0),
              status: PayslipStatus.inValidation,
            ),
            Payslip(
              id: 'p1',
              month: _month(1),
              status: PayslipStatus.available,
            ),
            Payslip(
              id: 'p2',
              month: _month(2),
              status: PayslipStatus.available,
            ),
            Payslip(
              id: 'p3',
              month: _month(3),
              status: PayslipStatus.available,
            ),
          ],
    permission: 'payroll.view',
  );

  @override
  Future<Uri> requestPayslipDownload(String payslipId) =>
      simulate(() => Uri.parse('https://example.invalid/payslips/$payslipId'));

  @override
  Future<PayrollRun> loadRun() => simulate(
    () => PayrollRun(
      id: 'run-1',
      month: _month(0),
      payslipsCalculated: 12,
      anomalies: 2,
      canValidate: true,
      steps: const <PayrollStep>[
        PayrollStep(
          kind: PayrollStepKind.preparation,
          state: PayrollStepState.done,
        ),
        PayrollStep(
          kind: PayrollStepKind.calculation,
          state: PayrollStepState.done,
        ),
        PayrollStep(
          kind: PayrollStepKind.verification,
          state: PayrollStepState.current,
        ),
        PayrollStep(
          kind: PayrollStepKind.validation,
          state: PayrollStepState.upcoming,
        ),
        PayrollStep(
          kind: PayrollStepKind.payment,
          state: PayrollStepState.upcoming,
        ),
      ],
    ),
    permission: 'payroll.validate',
  );

  @override
  Future<void> validateRun(String runId) => simulate(() {});
}

class DemoHomeRepository extends DemoBase implements HomeRepository {
  DemoHomeRepository(super.ref);

  @override
  Future<HomeOverview> loadOverview() => simulate(
    () => HomeOverview(
      unreadNotifications: settings.emptyData ? 0 : 3,
      todos: settings.emptyData
          ? const <HomeTodo>[]
          : const <HomeTodo>[
              HomeTodo(
                title: 'Heures contestées',
                subtitle: 'Mardi · réponse attendue',
                kind: HomeTodoKind.hoursDispute,
                targetId: 'e-disputed',
              ),
              HomeTodo(
                title: 'Bulletin disponible',
                subtitle: 'Le mois dernier',
                kind: HomeTodoKind.payslip,
              ),
            ],
      todayMinutes: 0,
      weekMinutes: 24 * 60,
      weekExpectedMinutes: 35 * 60,
      pendingDays: 1,
      leaveBalanceDays: 12,
    ),
  );
}

class DemoNotificationRepository extends DemoBase
    implements NotificationRepository {
  DemoNotificationRepository(super.ref);

  @override
  Future<List<AppNotification>> loadNotifications() => simulate(() {
    if (settings.emptyData) return const <AppNotification>[];
    final DateTime now = DateTime.now();
    return <AppNotification>[
      AppNotification(
        id: 'n1',
        category: NotificationCategory.hours,
        title: 'Heures contestées',
        body: 'Votre responsable a commenté mardi.',
        createdAt: now.subtract(const Duration(hours: 2)),
        isUnread: true,
      ),
      AppNotification(
        id: 'n2',
        category: NotificationCategory.leave,
        title: 'Congé approuvé',
        body: 'Votre demande a été validée.',
        createdAt: now.subtract(const Duration(hours: 20)),
        isUnread: true,
      ),
      AppNotification(
        id: 'n3',
        category: NotificationCategory.payroll,
        title: 'Bulletin disponible',
        body: 'Le bulletin du mois dernier est prêt.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        isUnread: true,
      ),
      AppNotification(
        id: 'n4',
        category: NotificationCategory.security,
        title: 'Nouvelle connexion',
        body: 'Un nouvel appareil a été utilisé.',
        createdAt: now.subtract(const Duration(days: 4)),
        isUnread: false,
      ),
    ];
  });

  @override
  Future<void> markAsRead(String id) => simulate(() {});
}

class DemoProfileRepository extends DemoBase implements ProfileRepository {
  DemoProfileRepository(super.ref);

  bool _twoFactor = true;
  bool _biometric = false;

  @override
  Future<ProfileOverview> loadProfile() => simulate(
    () => ProfileOverview(
      displayName: 'Amina Koffi',
      roleLabel: 'Collaboratrice',
      teamName: 'Équipe Atelier',
      twoFactorEnabled: _twoFactor,
      biometricEnabled: _biometric,
      connectedDevices: 2,
    ),
  );

  @override
  Future<void> setTwoFactor({required bool enabled}) =>
      simulate(() => _twoFactor = enabled);

  @override
  Future<void> setBiometric({required bool enabled}) =>
      simulate(() => _biometric = enabled);

  @override
  Future<void> requestDataExport() => simulate(() {});
}

class DemoTeamRepository extends DemoBase implements TeamRepository {
  DemoTeamRepository(super.ref);

  late final List<TeamTimesheet> _items = <TeamTimesheet>[
    TeamTimesheet(
      memberId: 'm1',
      memberName: 'Amina Koffi',
      entry: TimesheetEntry(
        id: 't1',
        date: DemoBase.monday.add(const Duration(days: 1)),
        start: const LocalTime(8, 30),
        end: const LocalTime(17, 30),
        breakMinutes: 60,
        durationMinutes: 480,
        status: TimesheetStatus.submitted,
        own: false,
        canConfirm: true,
        canContest: true,
      ),
    ),
    TeamTimesheet(
      memberId: 'm2',
      memberName: 'Sara Mensah',
      entry: TimesheetEntry(
        id: 't2',
        date: DemoBase.monday.add(const Duration(days: 1)),
        start: const LocalTime(9, 0),
        end: const LocalTime(19, 30),
        breakMinutes: 30,
        durationMinutes: 600,
        status: TimesheetStatus.submitted,
        own: false,
        canConfirm: true,
        canContest: true,
      ),
    ),
    TeamTimesheet(
      memberId: 'm3',
      memberName: 'Paul Adjei',
      entry: TimesheetEntry(
        id: 't3',
        date: DemoBase.monday,
        start: const LocalTime(8, 0),
        end: const LocalTime(16, 0),
        breakMinutes: 30,
        durationMinutes: 450,
        status: TimesheetStatus.disputed,
        own: false,
        canConfirm: true,
      ),
      lastComment: "Heure de fin à vérifier, en attente de la réponse de Paul.",
    ),
  ];

  @override
  Future<TeamOverview> loadTeam() => simulate(() {
    final Set<String> done = ref.read(demoReviewedProvider);
    final List<TeamTimesheet> items = <TeamTimesheet>[
      if (!settings.emptyData)
        for (final TeamTimesheet t in _items)
          if (!done.contains(t.entry.id)) t,
    ];
    bool waiting(TeamTimesheet t) => t.entry.needsAnswer;
    final List<TeamTimesheet> pending = <TeamTimesheet>[
      for (final TeamTimesheet t in items)
        if (!waiting(t)) t,
    ];
    return TeamOverview(
      pendingCount: pending.length,
      pending: pending,
      waiting: items.where(waiting).toList(),
    );
  }, permission: 'attendance.review');

  @override
  Future<List<TeamMember>> loadMembers() => simulate(
    () => const <TeamMember>[
      TeamMember(
        id: 'm1',
        name: 'Amina Koffi',
        jobTitle: 'Technicienne atelier',
        hasAccount: true,
      ),
      TeamMember(id: 'm2', name: 'Sara Mensah', hasAccount: true),
      TeamMember(id: 'm3', name: 'Paul Adjei', hasAccount: false),
    ],
    permission: 'employees.view',
  );

  @override
  Future<void> setManager(String employeeId, String? managerId) =>
      simulate(() {});

  @override
  Future<EmployeeFile> loadEmployee(String id) => simulate(
    () => EmployeeFile(
      id: id,
      name: 'Amina Koffi',
      jobTitle: 'Technicienne atelier',
      teamName: 'Équipe Atelier',
      managerName: 'Marc Dupont',
      contractLabel: 'CDI · 35 h',
      arrivalDate: DateTime(DemoBase.today.year - 2, 3, 14),
      email: 'amina@atelier-demo.com',
      monthMinutes: 118 * 60,
      leaveBalanceDays: 12,
      disputedCount: 1,
    ),
    permission: 'employees.view',
  );

  @override
  Future<TeamSchedule> loadSchedule() => simulate(
    () => TeamSchedule(
      teamName: 'Équipe Atelier',
      weekStart: DemoBase.monday,
      weekEnd: DemoBase.monday.add(const Duration(days: 4)),
      rows: const <ScheduleRow>[
        ScheduleRow(
          name: 'Amina K.',
          cells: <ScheduleCell>[
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 17),
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 17),
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 17),
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 17),
            ScheduleCell(kind: ShiftKind.off),
          ],
        ),
        ScheduleRow(
          name: 'Sara M.',
          cells: <ScheduleCell>[
            ScheduleCell(kind: ShiftKind.work, startHour: 9, endHour: 18),
            ScheduleCell(kind: ShiftKind.work, startHour: 9, endHour: 18),
            ScheduleCell(kind: ShiftKind.leave),
            ScheduleCell(kind: ShiftKind.leave),
            ScheduleCell(kind: ShiftKind.leave),
          ],
        ),
        ScheduleRow(
          name: 'Paul A.',
          cells: <ScheduleCell>[
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 16),
            ScheduleCell(kind: ShiftKind.off),
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 16),
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 16),
            ScheduleCell(kind: ShiftKind.work, startHour: 8, endHour: 16),
          ],
        ),
      ],
      alerts: const <String>[
        'Vendredi : un seul collaborateur prévu. Pensez à couvrir ce créneau.',
      ],
    ),
    permission: 'schedules.manage',
  );

  @override
  Future<ReportsOverview> loadReports() => simulate(
    () => ReportsOverview(
      monthLabelDate: DemoBase.today,
      validatedMinutes: 412 * 60,
      absenceDays: 9,
      weeklyMinutes: const <int>[98 * 60, 104 * 60, 110 * 60, 100 * 60],
      anomalies: const <ReportAnomaly>[
        ReportAnomaly(
          title: 'Heures supplémentaires inhabituelles',
          needsReview: true,
        ),
        ReportAnomaly(title: 'Pauses manquantes', needsReview: false),
      ],
    ),
    permission: 'reports.view',
  );
}

class DemoAssistantRepository extends DemoBase implements AssistantRepository {
  DemoAssistantRepository(super.ref);

  @override
  Future<AssistantAnswer> ask(String question) => simulate(
    () => const AssistantAnswer(
      text:
          "Suggestion (démo) : trois déclarations de la semaine dépassent 9 h. "
          'Vérifiez-les avant de les confirmer.',
    ),
    delay: const Duration(milliseconds: 900),
  );
}

class DemoRoleRepository extends DemoBase implements RoleRepository {
  DemoRoleRepository(super.ref);

  final Map<String, Set<String>> _granted = <String, Set<String>>{
    'hr': <String>{
      'employees.view',
      'employees.update',
      'leave.review',
      'reports.view',
    },
    'payroll': <String>{
      'payroll.view',
      'payroll.calculate',
      'payroll.validate',
    },
    'manager': <String>{
      'attendance.review',
      'leave.review',
      'schedules.manage',
    },
  };

  static const List<RoleSummary> _roles = <RoleSummary>[
    RoleSummary(id: 'hr', label: 'Responsable RH', memberCount: 2),
    RoleSummary(id: 'payroll', label: 'Responsable paie', memberCount: 1),
    RoleSummary(id: 'manager', label: "Chef d'équipe", memberCount: 4),
  ];

  static const List<String> _keys = <String>[
    'employees.view',
    'employees.update',
    'attendance.review',
    'schedules.manage',
    'leave.review',
    'payroll.view',
    'payroll.calculate',
    'payroll.validate',
    'reports.view',
  ];

  @override
  Future<List<RoleSummary>> loadRoles() =>
      simulate(() => _roles, permission: 'roles.manage');

  @override
  Future<RoleDetails> loadRole(String roleId) => simulate(
    () => RoleDetails(
      role: _roles.firstWhere((RoleSummary r) => r.id == roleId),
      scopeLabel: 'Entreprise',
      permissions: <RolePermission>[
        for (final String k in _keys)
          RolePermission(
            key: k,
            granted: _granted[roleId]?.contains(k) ?? false,
          ),
      ],
    ),
    permission: 'roles.manage',
  );

  @override
  Future<void> setPermission({
    required String roleId,
    required String permissionKey,
    required bool granted,
  }) => simulate(() {
    final Set<String> set = _granted.putIfAbsent(roleId, () => <String>{});
    granted ? set.add(permissionKey) : set.remove(permissionKey);
  });
}

class DemoBillingAdminRepository extends DemoBase
    implements BillingAdminRepository {
  DemoBillingAdminRepository(super.ref);

  bool _active = true;

  @override
  Future<SubscriptionOverview> loadSubscription() => simulate(
    () => SubscriptionOverview(
      planName: 'Business',
      cycle: BillingCycle.annual,
      status: SubscriptionStatus.active,
      endsAtNextDate: !_active,
      nextDate: DemoBase.today.add(const Duration(days: 200)),
      seatsUsed: 12,
      seatLimit: 50,
      invoices: <Invoice>[
        Invoice(
          id: 'i1',
          month: DateTime(DemoBase.today.year, DemoBase.today.month - 1),
          amount: const Money(minorUnits: 49000, currency: 'EUR'),
          paid: true,
        ),
        Invoice(
          id: 'i2',
          month: DateTime(DemoBase.today.year - 1, DemoBase.today.month),
          amount: const Money(minorUnits: 49000, currency: 'EUR'),
          paid: true,
        ),
      ],
    ),
    permission: 'subscriptions.manage',
  );

  @override
  Future<void> cancelSubscription() => simulate(() => _active = false);

  @override
  Future<void> resumeSubscription() => simulate(() => _active = true);

  @override
  Future<BillingRestriction> loadRestriction() => simulate(
    () => BillingRestriction(
      graceUntil: DemoBase.today.add(const Duration(days: 8)),
      capabilities: const <CapabilityState>[
        CapabilityState(
          capability: RestrictedCapability.viewData,
          available: true,
        ),
        CapabilityState(
          capability: RestrictedCapability.regularize,
          available: true,
        ),
        CapabilityState(
          capability: RestrictedCapability.exportData,
          available: true,
        ),
        CapabilityState(
          capability: RestrictedCapability.createEmployees,
          available: false,
        ),
      ],
    ),
  );

  @override
  Future<void> requestCompanyDataExport() => simulate(() {});
}

class DemoAuditRepository extends DemoBase implements AuditRepository {
  DemoAuditRepository(super.ref);

  @override
  Future<List<AuditEntry>> loadEntries() => simulate(() {
    if (settings.emptyData) return const <AuditEntry>[];
    final DateTime now = DateTime.now();
    return <AuditEntry>[
      AuditEntry(
        id: 'a1',
        category: AuditCategory.payroll,
        title: 'Bulletins consultés',
        actor: 'Sophie Laurent',
        at: now.subtract(const Duration(minutes: 40)),
      ),
      AuditEntry(
        id: 'a2',
        category: AuditCategory.roles,
        title: 'Permission « Valider la paie » accordée',
        actor: 'Jean Martin',
        at: now.subtract(const Duration(hours: 5)),
      ),
      AuditEntry(
        id: 'a3',
        category: AuditCategory.hours,
        title: 'Heures contestées',
        actor: 'Marc Dupont',
        at: now.subtract(const Duration(days: 1)),
      ),
      AuditEntry(
        id: 'a4',
        category: AuditCategory.access,
        title: 'Connexion depuis un nouvel appareil',
        actor: 'Amina Koffi',
        at: now.subtract(const Duration(days: 3)),
      ),
    ];
  }, permission: 'roles.manage');
}
