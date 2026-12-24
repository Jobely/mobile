import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/support/domain/support_models.dart';
import 'package:jobely/features/support/domain/support_repository.dart';

/// L'adresse vient du serveur ; le message part de la messagerie de l'appareil.
class ApiSupportRepository implements SupportRepository {
  const ApiSupportRepository(this._api, {required this.openUrl});

  final ApiClient _api;

  /// `false` si aucune messagerie n'a pu être ouverte.
  final Future<bool> Function(Uri url) openUrl;

  @override
  Future<ContactInfo> loadContactInfo() async {
    final JsonMap json = await _api.public('GET', '/reference/contact');
    return ContactInfo(email: json['email'] as String);
  }

  @override
  Future<bool> openMessage(ContactMessage message) {
    // `Uri(queryParameters:)` écrirait des « + » à la place des espaces.
    final String subject = Uri.encodeComponent(message.subject);
    final String body = Uri.encodeComponent(message.body);
    return openUrl(
      Uri.parse('mailto:${message.to}?subject=$subject&body=$body'),
    );
  }
}
