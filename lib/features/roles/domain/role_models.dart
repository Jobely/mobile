import 'package:jobely/core/domain/person_ref.dart';

/// Droit qu'une entreprise peut donner à une responsabilité qu'elle crée.
/// Jamais les salaires ni la paie : le serveur les refuserait.
enum RoleRight {
  hours,
  leave,
  employees,
  activities,
  invite;

  /// N'a de sens que pour toute l'entreprise, donc jamais sur un groupe.
  bool get companyWide => this == activities || this == invite;
}

/// Sur quoi une responsabilité se donne.
enum RoleExtent { company, groups, any }

typedef GroupRef = ({String id, String name});

class RoleHolder {
  const RoleHolder({
    required this.employeeId,
    required this.name,
    this.groups = const <GroupRef>[],
  });

  final String employeeId;
  final String name;

  /// Vide : toute l'entreprise.
  final List<GroupRef> groups;
}

/// Type de responsabilité, fourni par Jobely ou créé par l'entreprise.
class RoleType {
  const RoleType({
    required this.id,
    required this.code,
    required this.name,
    required this.extent,
    this.builtIn = true,
    this.active = true,
    this.rights = const <RoleRight>{},
    this.holders = const <RoleHolder>[],
  });

  static const String teamLeader = 'team_leader';

  final String id;
  final String code;

  /// Donné par le serveur, dans la langue du téléphone s'il vient de Jobely.
  final String name;
  final RoleExtent extent;
  final bool builtIn;

  /// Désactivé : ceux qui le portent n'ont plus ses droits, jusqu'à sa
  /// réactivation.
  final bool active;

  /// Vide pour un type fourni par Jobely.
  final Set<RoleRight> rights;
  final List<RoleHolder> holders;
}

/// Responsabilités d'une personne : code du type → groupes concernés ; aucun
/// groupe : toute l'entreprise.
typedef RoleChoices = Map<String, Set<String>>;

/// Une ou plusieurs personnes, avec un ou plusieurs chefs d'équipe.
class WorkGroup {
  const WorkGroup({
    required this.id,
    required this.name,
    required this.members,
    required this.leaders,
  });

  final String id;
  final String name;
  final List<PersonRef> members;
  final List<PersonRef> leaders;
}

class WorkGroups {
  const WorkGroups({required this.items, this.leadersActive = true});

  final List<WorkGroup> items;

  /// Faux : l'entreprise a désactivé la responsabilité « chef d'équipe ».
  final bool leadersActive;
}
