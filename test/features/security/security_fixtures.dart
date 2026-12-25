import 'package:jobely/core/network/api_client.dart';

JsonMap meJson({
  bool enabled = false,
  int codes = 0,
  String? deadline,
  bool setupRequired = false,
  List<String> permissions = const <String>[],
}) => <String, dynamic>{
  'user': <String, dynamic>{
    'id': 'u1',
    'email': 'awa@atelier.tg',
    'emailVerified': true,
  },
  'company': <String, dynamic>{'id': 'c1', 'displayName': 'Atelier'},
  'employee': <String, dynamic>{
    'id': 'e1',
    'firstName': 'Awa',
    'lastName': 'Koffi',
    'jobTitle': null,
  },
  'permissions': permissions,
  'subscriptionActive': true,
  'mfa': <String, dynamic>{
    'enabled': enabled,
    'recoveryCodesLeft': codes,
    'deadline': deadline,
    'setupRequired': setupRequired,
  },
};
