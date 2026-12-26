import 'package:jobely/core/domain/person_ref.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/local_time.dart';
import 'package:jobely/core/domain/money.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/dev/demo/demo_base.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';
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
import 'package:jobely/features/notifications/domain/reminder_settings.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/domain/compensation_repository.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/domain/contribution_repository.dart';
import 'package:jobely/features/payroll/domain/pay_month.dart';
import 'package:jobely/features/payroll/domain/payroll_repository.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/domain/personal_data_repository.dart';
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
    // Trois semaines passées, confirmées sauf une journée à corriger ; le
    // vendredi dernier est férié et le jeudi d'avant une permission.
    for (int d = -21; d < 0; d++)
      if ((d + 21) % 7 < 5 && d != -3 && d != -11)
        TimesheetEntry(
          id: 'p$d',
          date: DemoBase.monday.add(Duration(days: d)),
          start: const LocalTime(8, 30),
          end: LocalTime(17, d.isEven ? 0 : 30),
          breakMinutes: 60,
          durationMinutes: d.isEven ? 450 : 480,
          status: d == -5
              ? TimesheetStatus.correctionRequested
              : TimesheetStatus.confirmed,
          editable: d == -5,
          categories: _categories,
        ),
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
      loadRange(
        weekStart,
        DateTime(weekStart.year, weekStart.month, weekStart.day + 6),
      );

  @override
  Future<WeekHours> loadRange(
    DateTime from,
    DateTime to, {
    String? employeeId,
  }) => simulate(() {
    final List<TimesheetEntry> list = <TimesheetEntry>[
      if (!settings.emptyData)
        for (final TimesheetEntry e in _entries)
          if (!e.date.isBefore(from) && !e.date.isAfter(to)) e,
    ];
    return WeekHours(
      weekStart: from,
      weekEnd: to,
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
          categories: draft.categories,
          project: draft.project,
          comment: draft.comment,
        );
        _entries.add(entry);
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
      categories: d.categories,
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
            categories: entry.categories,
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
      categories: e.categories,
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

  final List<WorkCategory> _categories = <WorkCategory>[
    const WorkCategory(id: 'c0', name: 'Général'),
  ];

  @override
  Future<List<WorkCategory>> loadCategories() => simulate(
    () => _categories.where((WorkCategory c) => c.isActive).toList(),
  );

  @override
  Future<List<WorkCategory>> loadAllCategories() =>
      simulate(() => List<WorkCategory>.of(_categories));

  @override
  Future<void> createCategory(String name) => simulate(
    () =>
        _categories.add(WorkCategory(id: 'c${_categories.length}', name: name)),
  );

  @override
  Future<void> updateCategory(
    WorkCategory before,
    WorkCategory after,
  ) => simulate(() {
    if (!after.isActive &&
        !_categories.any((WorkCategory c) => c.isActive && c.id != before.id)) {
      throw const AppFailure(AppFailureType.lastWorkCategory);
    }
    _categories[_categories.indexWhere((WorkCategory c) => c.id == before.id)] =
        after;
  });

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
      id: 'permission',
      name: 'Permission',
      isPaid: true,
      requiresBalance: false,
      needsApproval: true,
      blocksOverdraw: false,
      isConfidential: false,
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
  final List<Holiday> _holidays = <Holiday>[
    Holiday(
      id: 'h1',
      date: DemoBase.monday.subtract(const Duration(days: 3)),
      name: 'Fête nationale',
      halfDay: false,
    ),
  ];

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

  @override
  Future<List<YearEndType>> loadYearEnd(int year, {double? keepDays}) =>
      notConfigured();

  @override
  Future<void> limitCarryOver(CarryOverLimit limit) => notConfigured();

  late final List<LeaveRequest> _requests = <LeaveRequest>[
    _request('l1', 'm1', 'Amina Koffi', 30, 34, LeaveStatus.pending, own: true),
    _request(
      'l4',
      'm1',
      'Amina Koffi',
      -10 - DemoBase.today.weekday,
      -10 - DemoBase.today.weekday,
      LeaveStatus.approved,
      type: 'Permission',
      own: true,
    ),
    _request(
      'l2',
      'm1',
      'Amina Koffi',
      -60,
      -58,
      LeaveStatus.approved,
      own: true,
    ),
    _request(
      'l3',
      'm1',
      'Amina Koffi',
      -120,
      -120,
      LeaveStatus.rejected,
      own: true,
    ),
    _request(
      'a1',
      'm2',
      'Sara Mensah',
      14,
      18,
      LeaveStatus.pending,
      advice: LeaveAdvice(
        absentCount: 1,
        absent: <TeamAbsence>[
          TeamAbsence(name: 'Kossi Adjei', start: _day(16), end: _day(17)),
        ],
      ),
    ),
    _request(
      'a2',
      'm3',
      'Paul Adjei',
      40,
      41,
      LeaveStatus.pending,
      advice: const LeaveAdvice(),
    ),
  ];

  static DateTime _day(int offset) =>
      DemoBase.today.add(Duration(days: offset));

  static LeaveRequest _request(
    String id,
    String employeeId,
    String name,
    int start,
    int end,
    LeaveStatus status, {
    String type = 'Congé payé',
    bool own = false,
    LeaveAdvice? advice,
  }) => LeaveRequest(
    id: id,
    employeeId: employeeId,
    employeeName: name,
    typeLabel: type,
    start: _day(start),
    end: _day(end),
    days: end - start + 1,
    status: status,
    own: own,
    canDecide: !own && status == LeaveStatus.pending,
    canWithdraw: own && status == LeaveStatus.pending,
    canCancel: !own && status == LeaveStatus.approved,
    advice: advice,
  );

  void _setStatus(String id, LeaveStatus status) {
    final int i = _requests.indexWhere((LeaveRequest r) => r.id == id);
    final LeaveRequest r = _requests[i];
    _requests[i] = LeaveRequest(
      id: r.id,
      employeeId: r.employeeId,
      employeeName: r.employeeName,
      typeLabel: r.typeLabel,
      start: r.start,
      end: r.end,
      days: r.days,
      status: status,
      own: r.own,
      canCancel: !r.own && status == LeaveStatus.approved,
    );
  }

  List<LeaveRequest> _where(bool Function(LeaveRequest r) test) =>
      settings.emptyData
      ? const <LeaveRequest>[]
      : _requests.where(test).toList();

  @override
  Future<List<LeaveType>> loadTypes() => simulate(
    () => <LeaveType>[
      for (final LeaveTypeRules t in _types)
        LeaveType(id: t.id!, label: t.name, needsApproval: t.needsApproval),
    ],
  );

  @override
  Future<LeavePreview> preview(LeaveRequestDraft draft) => simulate(() {
    final double days = draft.end.difference(draft.start).inDays + 1;
    return LeavePreview(
      days: days,
      immediate: draft.employeeId != null || draft.typeId == 'sick',
      balanceDays: draft.typeId == 'paid' ? 12 : null,
      balanceAfterDays: draft.typeId == 'paid' ? 12 - days : null,
    );
  });

  @override
  Future<void> submit(LeaveRequestDraft draft, {String? comment}) => simulate(
    () => _requests.insert(
      0,
      LeaveRequest(
        id: 'l${_requests.length + 1}',
        employeeId: draft.employeeId ?? 'm1',
        employeeName: 'Amina Koffi',
        typeLabel: _types
            .firstWhere((LeaveTypeRules t) => t.id == draft.typeId)
            .name,
        start: draft.start,
        end: draft.end,
        days: draft.end.difference(draft.start).inDays + 1,
        status: draft.employeeId == null && draft.typeId == 'paid'
            ? LeaveStatus.pending
            : LeaveStatus.approved,
        own: draft.employeeId == null,
        canWithdraw: draft.employeeId == null,
        comment: comment,
      ),
    ),
  );

  @override
  Future<List<LeaveRequest>> loadRequests({String? employeeId}) => simulate(
    () => _where(
      (LeaveRequest r) =>
          employeeId == null ? r.own : r.employeeId == employeeId,
    ),
  );

  @override
  Future<LeaveDetails> loadRequest(String id) => simulate(
    () => LeaveDetails(
      request: _requests.firstWhere((LeaveRequest r) => r.id == id),
      history: <LeaveEvent>[
        LeaveEvent(type: LeaveEventType.submitted, at: DemoBase.today),
      ],
    ),
  );

  @override
  Future<List<LeaveRequest>> loadToDecide() => simulate(
    () => _where((LeaveRequest r) => r.canDecide),
    permission: 'leave.review',
  );

  @override
  Future<int> countToDecide() =>
      simulate(() => _where((LeaveRequest r) => r.canDecide).length);

  @override
  Future<List<LeaveRequest>> loadAbsences(DateTime from, DateTime to) =>
      simulate(
        () => _where(
          (LeaveRequest r) =>
              !r.own &&
              r.status == LeaveStatus.approved &&
              !r.end.isBefore(from) &&
              !r.start.isAfter(to),
        ),
      );

  @override
  Future<void> approve(String id) =>
      simulate(() => _setStatus(id, LeaveStatus.approved));

  @override
  Future<void> reject(String id, {required String reason}) =>
      simulate(() => _setStatus(id, LeaveStatus.rejected));

  @override
  Future<void> cancel(String id, {String? reason}) =>
      simulate(() => _setStatus(id, LeaveStatus.cancelled));
}

class DemoPayrollRepository extends DemoBase implements PayrollRepository {
  DemoPayrollRepository(super.ref);

  static Money _eur(int amount) =>
      Money(minorUnits: amount * 100, currency: 'EUR');

  static DateTime get _last {
    final DateTime n = DemoBase.today;
    return DateTime(n.year, n.month - 1);
  }

  static PayItem _item(
    String id,
    String name,
    int total,
    PayStatus status, {
    List<PayAlert> alerts = const <PayAlert>[],
  }) => PayItem(
    employeeId: id,
    name: name,
    status: status,
    total: _eur(total),
    alerts: alerts,
    version: id,
    canValidate: status != PayStatus.validated,
    payment: status == PayStatus.validated ? _payment(total) : null,
    canPay: status == PayStatus.validated,
  );

  static PayPayment _payment(int total) => PayPayment(
    status: PaymentStatus.pending,
    paid: _eur(0),
    remaining: _eur(total),
  );

  static List<PayItem> get _items => <PayItem>[
    _item(
      'm1',
      'Amina Koffi',
      2140,
      PayStatus.open,
      alerts: const <PayAlert>[PayAlert(PayAlertKind.hoursPending, 2)],
    ),
    _item('m2', 'Sara Mensah', 1850, PayStatus.validated),
  ];

  static List<PayLine> get _lines => <PayLine>[
    PayLine(
      key: 'comp-1',
      kind: PayLineKind.compensation,
      type: CompensationType.monthly,
      amount: _eur(2040),
      proposed: _eur(2040),
      rate: _eur(2040),
      editable: PayLineField.amount,
    ),
    PayLine(
      key: 'extra-1',
      kind: PayLineKind.bonus,
      label: 'Prime de panier',
      amount: _eur(100),
      editable: PayLineField.remove,
    ),
  ];

  @override
  Future<PayMonth> loadMonth(DateTime month) => simulate(() {
    final List<PayItem> items = settings.emptyData ? <PayItem>[] : _items;
    return PayMonth(
      month: month,
      total: _eur(items.isEmpty ? 0 : 3990),
      items: items,
      others: const <({String id, String name})>[
        (id: 'm3', name: 'Paul Adjei'),
      ],
    );
  }, permission: 'payroll.estimate.view');

  @override
  Future<PaySheet> loadSheet(DateTime month, String employeeId) => simulate(
    () => PaySheet(
      item: _items.firstWhere(
        (PayItem i) => i.employeeId == employeeId,
        orElse: () => _items.first,
      ),
      month: month,
      canEdit: employeeId == 'm1',
      lines: _lines,
    ),
    permission: 'payroll.estimate.view',
  );

  @override
  Future<void> setLine(
    DateTime month,
    String employeeId,
    String key,
    PayLineInput input,
  ) => simulate(() {});

  @override
  Future<void> clearLine(DateTime month, String employeeId, String key) =>
      simulate(() {});

  @override
  Future<void> addExtra(
    DateTime month,
    String employeeId, {
    required PayLineKind kind,
    required String label,
    required String amount,
  }) => simulate(() {});

  @override
  Future<void> prepare(DateTime month, List<PayItem> items) => simulate(() {});

  @override
  Future<void> validate(DateTime month, List<PayItem> items) => simulate(() {});

  @override
  Future<void> addPayouts(DateTime month, PayoutDraft draft) => simulate(() {});

  @override
  Future<void> cancelPayout(
    DateTime month,
    String employeeId,
    String payoutId,
    String reason,
  ) => simulate(() {});

  // Pas de faux document : les fichiers viennent du serveur.
  @override
  Future<SharedDocument> recap(
    DateTime month,
    String employeeId,
    String lang,
  ) => notConfigured();

  @override
  Future<SharedDocument> ownRecap(DateTime month, String lang) =>
      notConfigured();

  @override
  Future<SharedDocument> export(
    DateTime month,
    PayExport content,
    String lang,
  ) => notConfigured();

  @override
  Future<PayrollSettings> loadSettings() => simulate(
    () => const PayrollSettings(
      fourEyes: false,
      employeeSeesEstimate: false,
      overtimeWeeklyHours: 40,
    ),
  );

  @override
  Future<void> saveSettings(PayrollSettings settings, {bool? fourEyes}) =>
      simulate(() {});

  @override
  Future<OwnPays> loadOwn() => simulate(
    () => OwnPays(
      items: <OwnPay>[
        if (!settings.emptyData)
          OwnPay(month: _last, total: _eur(2140), validatedAt: DemoBase.today),
      ],
    ),
    permission: 'payroll.own.view',
  );

  @override
  Future<OwnPay> loadOwnMonth(DateTime month) => simulate(
    () => OwnPay(
      month: month,
      total: _eur(2140),
      validatedAt: DemoBase.today,
      lines: _lines,
    ),
    permission: 'payroll.own.view',
  );
}

class DemoHomeRepository extends DemoBase implements HomeRepository {
  DemoHomeRepository(super.ref);

  @override
  Future<HomeOverview> loadOverview() => simulate(
    () => HomeOverview(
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
                title: 'Paie validée',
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

  final Set<String> _read = <String>{'n4'};

  List<AppNotification> get _all {
    if (settings.emptyData) return const <AppNotification>[];
    final DateTime now = DateTime.now();
    AppNotification item(
      String id,
      NotificationKind kind,
      Duration age, {
      String? person,
      String? subject,
      DateTime? month,
      DateTime? start,
    }) => AppNotification(
      id: id,
      kind: kind,
      createdAt: now.subtract(age),
      isUnread: !_read.contains(id),
      personName: person,
      subjectId: subject,
      date: kind == NotificationKind.hoursDisputed ? DemoBase.today : null,
      month: month,
      start: start,
      end: start,
    );
    return <AppNotification>[
      item(
        'n1',
        NotificationKind.hoursDisputed,
        const Duration(hours: 2),
        subject: 'e-disputed',
      ),
      item(
        'n2',
        NotificationKind.leaveApproved,
        const Duration(hours: 20),
        start: DemoBase.today,
      ),
      item(
        'n3',
        NotificationKind.payValidated,
        const Duration(days: 1, hours: 3),
        month: DateTime(now.year, now.month - 1),
      ),
      item(
        'n4',
        NotificationKind.managerChanged,
        const Duration(days: 4),
        person: 'Kossi Mensah',
      ),
    ];
  }

  int get _unread => _all.where((AppNotification n) => n.isUnread).length;

  @override
  Future<NotificationList> load({required bool unreadOnly, String? cursor}) =>
      simulate(
        () => NotificationList(
          unread: _unread,
          items: <AppNotification>[
            for (final AppNotification n in _all)
              if (n.isUnread || !unreadOnly) n,
          ],
        ),
      );

  @override
  Future<int> countUnread() => simulate(() => _unread);

  @override
  Future<int> markAsRead(String id) => simulate(() {
    _read.add(id);
    return _unread;
  });

  @override
  Future<bool> registerDevice(
    String installationId, {
    required bool ios,
    required String language,
  }) => simulate(() => false);

  @override
  Future<int> markAllAsRead(String lastId) => simulate(() {
    _read.addAll(<String>['n1', 'n2', 'n3', 'n4']);
    return _unread;
  });

  Set<NotificationCategory> _ringing = NotificationCategory.values.toSet();
  ReminderSettings _reminders = const ReminderSettings();

  @override
  Future<Set<NotificationCategory>> loadPreferences() =>
      simulate(() => _ringing);

  @override
  Future<Set<NotificationCategory>> savePreferences(
    Set<NotificationCategory> ringing,
  ) => simulate(() => _ringing = ringing);

  @override
  Future<ReminderSettings> loadReminders() => simulate(() => _reminders);

  @override
  Future<void> saveReminders(ReminderSettings settings) =>
      simulate(() => _reminders = settings);
}

class DemoProfileRepository extends DemoBase implements ProfileRepository {
  DemoProfileRepository(super.ref);

  bool _biometric = false;

  @override
  Future<ProfileOverview> loadProfile() => simulate(
    () => ProfileOverview(
      displayName: 'Amina Koffi',
      roleLabel: 'Collaboratrice',
      teamName: 'Équipe Atelier',
      biometricEnabled: _biometric,
    ),
  );

  @override
  Future<void> setBiometric({required bool enabled}) =>
      simulate(() => _biometric = enabled);
}

class DemoPersonalDataRepository extends DemoBase
    implements PersonalDataRepository {
  DemoPersonalDataRepository(super.ref);

  static const String _me = 'Amina Koffi';

  final Map<FileField, String?> _file = <FileField, String?>{
    FileField.firstName: 'Amina',
    FileField.lastName: 'Koffi',
    FileField.jobTitle: 'Couturière',
    FileField.workEmail: 'amina@demo.test',
    FileField.workPhone: null,
    FileField.employeeNumber: 'A-014',
    FileField.hiredOn: '2024-03-04',
  };

  late List<TeamDataRequest> _all = <TeamDataRequest>[
    TeamDataRequest(
      request: DataRequest(
        id: 'd1',
        field: FileField.jobTitle,
        value: "Cheffe d'atelier",
        status: DataRequestStatus.received,
        receivedAt: DemoBase.monday,
        dueAt: DemoBase.monday.add(const Duration(days: 30)),
      ),
      employeeId: 'm2',
      employeeName: 'Sara Mensah',
      archived: false,
      own: false,
      canDecide: true,
      current: 'Couturière',
    ),
  ];

  OwnDataRequests get _own => OwnDataRequests(
    file: Map<FileField, String?>.of(_file),
    items: <DataRequest>[
      for (final TeamDataRequest r in _all)
        if (r.own) r.request,
    ],
  );

  @override
  Future<SharedDocument> export(String lang) => notConfigured();

  @override
  Future<OwnDataRequests> loadOwn() => simulate(() => _own);

  @override
  Future<OwnDataRequests> create({
    FileField? field,
    String? value,
    String? message,
  }) => simulate(() {
    final DateTime now = DateTime.now();
    _all = <TeamDataRequest>[
      ..._all,
      TeamDataRequest(
        request: DataRequest(
          id: 'd${_all.length + 1}',
          field: field,
          value: value,
          message: message,
          status: DataRequestStatus.received,
          receivedAt: now,
          dueAt: now.add(const Duration(days: 30)),
        ),
        employeeId: 'm1',
        employeeName: _me,
        archived: false,
        own: true,
        canDecide: false,
        current: _file[field],
      ),
    ];
    return _own;
  });

  @override
  Future<OwnDataRequests> withdraw(String id) => simulate(() {
    _close(id, DataRequestStatus.withdrawn, null);
    return _own;
  });

  @override
  Future<List<TeamDataRequest>> loadTeam({required bool closed}) => simulate(
    () => <TeamDataRequest>[
      for (final TeamDataRequest r in _all)
        if (r.request.status.isOpen != closed) r,
    ],
  );

  @override
  Future<int> countToHandle() =>
      simulate(() => _all.where((TeamDataRequest r) => r.canDecide).length);

  @override
  Future<void> accept(String id, {String? answer}) =>
      simulate(() => _close(id, DataRequestStatus.fulfilled, answer));

  @override
  Future<void> refuse(String id, String reason) =>
      simulate(() => _close(id, DataRequestStatus.rejected, reason));

  void _close(String id, DataRequestStatus status, String? answer) =>
      _all = <TeamDataRequest>[
        for (final TeamDataRequest r in _all)
          if (r.request.id != id)
            r
          else
            TeamDataRequest(
              request: DataRequest(
                id: id,
                field: r.request.field,
                value: r.request.value,
                message: r.request.message,
                status: status,
                receivedAt: r.request.receivedAt,
                dueAt: r.request.dueAt,
                closedAt: DateTime.now(),
                answer: answer,
                handledBy: r.own ? null : _me,
              ),
              employeeId: r.employeeId,
              employeeName: r.employeeName,
              archived: r.archived,
              own: r.own,
              canDecide: false,
              current: r.current,
            ),
      ];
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
  Future<Departure> previewDeparture(String employeeId, DateTime? leftOn) =>
      notConfigured();

  @override
  Future<void> recordDeparture(String employeeId, DateTime? leftOn) =>
      notConfigured();

  @override
  Future<void> restore(String employeeId) => notConfigured();

  @override
  Future<List<TeamMember>> loadMembers({bool departed = false}) => simulate(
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
  Future<EmployeeFile> loadEmployee(String id) => simulate(
    () => EmployeeFile(
      id: id,
      name: 'Amina Koffi',
      jobTitle: 'Technicienne atelier',
      teamName: 'Équipe Atelier',
      groups: const <({String name, List<String> leaders})>[
        (name: 'Atelier', leaders: <String>['Marc Dupont']),
      ],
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

  static const int _limit = 10;
  final List<AssistantMessage> _messages = <AssistantMessage>[];
  bool _enabled = false;
  int _used = 0;

  AssistantOverview get _overview => AssistantOverview(
    available: true,
    enabled: _enabled,
    canEnable: true,
    usage: (used: _used, limit: _limit),
    todo: const AssistantTodo(hoursToReview: 3, leaveToReview: 1),
    messages: List<AssistantMessage>.of(_messages),
  );

  @override
  Future<AssistantOverview> load() => simulate(() => _overview);

  @override
  Future<({List<AssistantMessage> messages, AssistantUsage usage})> ask(
    String question,
  ) => simulate(() {
    if (_used >= _limit) throw const AppFailure(AppFailureType.assistantLimit);
    _used++;
    final List<AssistantMessage> added = <AssistantMessage>[
      AssistantMessage(id: 'q$_used', mine: true, text: question),
      AssistantMessage(
        id: 'a$_used',
        mine: false,
        text:
            'Réponse de démonstration : trois déclarations attendent votre '
            'contrôle, dont une de plus de 9 h. Vérifiez-les avant de confirmer.',
      ),
    ];
    _messages.addAll(added);
    return (messages: added, usage: (used: _used, limit: _limit));
  }, delay: const Duration(milliseconds: 900));

  @override
  Future<void> clear() => simulate(_messages.clear);

  @override
  Future<AssistantOverview> setEnabled({required bool enabled}) => simulate(() {
    _enabled = enabled;
    return _overview;
  });
}

class DemoRoleRepository extends DemoBase implements RoleRepository {
  DemoRoleRepository(super.ref);

  static const String _permission = 'roles.assign';

  static const PersonRef _amina = (id: 'm1', name: 'Amina Koffi');
  static const PersonRef _sara = (id: 'm2', name: 'Sara Mensah');
  static const List<PersonRef> _people = <PersonRef>[
    _amina,
    _sara,
    (id: 'm3', name: 'Paul Adjei'),
  ];

  int _next = 1;
  List<WorkGroup> _groups = const <WorkGroup>[
    WorkGroup(
      id: 'g1',
      name: 'Atelier',
      members: _people,
      leaders: <PersonRef>[_sara],
    ),
  ];
  List<RoleType> _types = const <RoleType>[
    RoleType(
      id: 'r1',
      code: RoleType.teamLeader,
      name: "Chef d'équipe",
      extent: RoleExtent.groups,
    ),
    RoleType(
      id: 'r2',
      code: 'hr_manager',
      name: 'Responsable RH',
      extent: RoleExtent.company,
    ),
    RoleType(
      id: 'r3',
      code: 'payroll_manager',
      name: 'Responsable paie',
      extent: RoleExtent.company,
    ),
    RoleType(
      id: 'r4',
      code: 'finance_manager',
      name: 'Responsable finance',
      extent: RoleExtent.company,
    ),
    RoleType(
      id: 'r5',
      code: 'c_demo',
      name: 'Référent absences',
      extent: RoleExtent.any,
      builtIn: false,
      rights: <RoleRight>{RoleRight.leave},
    ),
  ];
  final Map<String, RoleChoices> _choices = <String, RoleChoices>{
    _sara.id: <String, Set<String>>{'hr_manager': <String>{}},
  };

  static List<PersonRef> _named(Set<String> ids) => <PersonRef>[
    for (final PersonRef p in _people)
      if (ids.contains(p.id)) p,
  ];

  List<RoleHolder> _holders(RoleType type) => <RoleHolder>[
    if (type.code == RoleType.teamLeader)
      for (final PersonRef p in _people)
        if (_groups.any((WorkGroup g) => g.leaders.contains(p)))
          RoleHolder(
            employeeId: p.id,
            name: p.name,
            groups: <GroupRef>[
              for (final WorkGroup g in _groups)
                if (g.leaders.contains(p)) (id: g.id, name: g.name),
            ],
          ),
    for (final PersonRef p in _people)
      if (_choices[p.id]?[type.code] case final Set<String> groups)
        RoleHolder(
          employeeId: p.id,
          name: p.name,
          groups: <GroupRef>[
            for (final WorkGroup g in _groups)
              if (groups.contains(g.id)) (id: g.id, name: g.name),
          ],
        ),
  ];

  RoleType _copy(
    RoleType t, {
    String? name,
    Set<RoleRight>? rights,
    bool? active,
  }) => RoleType(
    id: t.id,
    code: t.code,
    name: name ?? t.name,
    extent: t.builtIn ? t.extent : _extent(rights ?? t.rights),
    builtIn: t.builtIn,
    active: active ?? t.active,
    rights: rights ?? t.rights,
    holders: _holders(t),
  );

  static RoleExtent _extent(Set<RoleRight> rights) =>
      rights.any((RoleRight r) => r.companyWide)
      ? RoleExtent.company
      : RoleExtent.any;

  @override
  Future<List<RoleType>> loadRoles() => simulate(
    () => <RoleType>[for (final RoleType t in _types) _copy(t)],
    permission: _permission,
  );

  @override
  Future<void> saveType({
    required String name,
    required Set<RoleRight> rights,
    String? id,
  }) => simulate(() {
    final String newId = 'n${_next++}';
    _types = <RoleType>[
      for (final RoleType t in _types)
        t.id == id ? _copy(t, name: name, rights: rights) : t,
      if (id == null)
        RoleType(
          id: newId,
          code: 'c_$newId',
          name: name,
          extent: _extent(rights),
          builtIn: false,
          rights: rights,
        ),
    ];
  }, permission: 'roles.manage');

  @override
  Future<void> setTypeActive(String id, {required bool active}) => simulate(() {
    _types = <RoleType>[
      for (final RoleType t in _types)
        t.id == id ? _copy(t, active: active) : t,
    ];
  }, permission: 'roles.manage');

  @override
  Future<void> setRoles(String employeeId, RoleChoices choices) => simulate(() {
    final Set<String> led = choices[RoleType.teamLeader] ?? const <String>{};
    _groups = <WorkGroup>[
      for (final WorkGroup g in _groups)
        WorkGroup(
          id: g.id,
          name: g.name,
          members: g.members,
          leaders: <PersonRef>[
            for (final PersonRef p in _people)
              if (p.id == employeeId
                  ? led.contains(g.id)
                  : g.leaders.contains(p))
                p,
          ],
        ),
    ];
    _choices[employeeId] = <String, Set<String>>{...choices}
      ..remove(RoleType.teamLeader);
  }, permission: _permission);

  @override
  Future<WorkGroups> loadGroups() => simulate(
    () => WorkGroups(items: _groups, leadersActive: _types.first.active),
    permission: 'organization.manage',
  );

  @override
  Future<void> saveGroup({
    required String name,
    required Set<String> memberIds,
    required Set<String> leaderIds,
    String? id,
  }) => simulate(() {
    final WorkGroup saved = WorkGroup(
      id: id ?? 'g${_next++}x',
      name: name,
      members: _named(memberIds),
      leaders: _named(leaderIds),
    );
    _groups = <WorkGroup>[
      for (final WorkGroup g in _groups) g.id == id ? saved : g,
      if (id == null) saved,
    ];
  }, permission: 'organization.manage');

  @override
  Future<void> closeGroup(String id) => simulate(() {
    _groups = <WorkGroup>[
      for (final WorkGroup g in _groups)
        if (g.id != id) g,
    ];
  }, permission: 'organization.manage');
}

class DemoCompensationRepository extends DemoBase
    implements CompensationRepository {
  DemoCompensationRepository(super.ref);

  static final DateTime _start = DateTime(DemoBase.today.year - 1);

  @override
  Future<List<MemberPay>> loadMembers() => simulate(
    () => const <MemberPay>[
      MemberPay(
        employeeId: 'm1',
        name: 'Amina Koffi',
        types: <CompensationType>[CompensationType.monthly],
      ),
      MemberPay(
        employeeId: 'm2',
        name: 'Sara Mensah',
        types: <CompensationType>[CompensationType.volunteer],
      ),
      MemberPay(
        employeeId: 'm3',
        name: 'Paul Adjei',
        types: <CompensationType>[],
      ),
    ],
    permission: 'payroll.estimate.view',
  );

  @override
  Future<MemberCompensation> load(String employeeId) => simulate(() {
    final CompensationVersion version = CompensationVersion(
      effectiveFrom: _start,
      amount: const Money(minorUnits: 150000, currency: 'XOF'),
    );
    return MemberCompensation(
      employeeId: employeeId,
      name: 'Amina Koffi',
      currency: 'XOF',
      canEdit: true,
      items: <Compensation>[
        Compensation(
          id: 'c1',
          type: CompensationType.monthly,
          startsOn: _start,
          current: version,
          history: <CompensationVersion>[version],
        ),
      ],
    );
  }, permission: 'payroll.estimate.view');

  @override
  Future<void> add(String employeeId, CompensationDraft draft) =>
      simulate(() {});

  @override
  Future<void> change(
    String employeeId,
    String compensationId, {
    required String amount,
    required DateTime effectiveFrom,
    String? reason,
  }) => simulate(() {});

  @override
  Future<void> end(
    String employeeId,
    String compensationId,
    DateTime? endedOn,
  ) => simulate(() {});
}

/// Valeurs inventées pour la démonstration : aucun taux réel.
class DemoContributionRepository extends DemoBase
    implements ContributionRepository {
  DemoContributionRepository(super.ref);

  static final List<ContributionVersion> _history = <ContributionVersion>[
    ContributionVersion(
      from: DateTime(DemoBase.today.year - 1),
      name: 'Cotisation exemple',
      mode: ContributionMode.percent,
      employee: '1',
      employer: '2.5',
      types: const <CompensationType>[CompensationType.monthly],
      excluded: const <PersonRef>[(id: 'm3', name: 'Paul Adjei')],
    ),
  ];

  @override
  Future<Contributions> load() => simulate(
    () => Contributions(
      currency: 'EUR',
      items: <Contribution>[
        if (!settings.emptyData)
          Contribution(id: 'k1', current: _history.first, history: _history),
      ],
    ),
    permission: 'payroll.estimate.view',
  );

  @override
  Future<void> create(ContributionDraft draft) => simulate(() {});

  @override
  Future<void> change(String id, ContributionDraft draft) => simulate(() {});

  @override
  Future<void> end(String id, DateTime from) => simulate(() {});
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
  Future<AuditPageData> load({
    AuditCategory? category,
    String? cursor,
  }) => simulate(() {
    final DateTime now = DateTime.now();
    return AuditPageData(
      items: <AuditEntry>[
        if (!settings.emptyData)
          for (final (AuditCategory c, String action, String actor, int hours)
              in <(AuditCategory, String, String, int)>[
                (
                  AuditCategory.payroll,
                  'payroll.month.view',
                  'Sophie Laurent',
                  1,
                ),
                (AuditCategory.roles, 'roles.changed', 'Jean Martin', 5),
                (AuditCategory.hours, 'time_period.close', 'Marc Dupont', 24),
                (
                  AuditCategory.access,
                  'account.mfa_enabled',
                  'Amina Koffi',
                  72,
                ),
              ])
            if (category == null || category == c)
              AuditEntry(
                id: action,
                action: action,
                category: c,
                actor: actor,
                at: now.subtract(Duration(hours: hours)),
              ),
      ],
    );
  }, permission: 'audit.view');
}
