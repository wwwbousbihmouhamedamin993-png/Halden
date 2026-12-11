import 'package:url_launcher/url_launcher.dart';

/// Support and legal destinations. TODO(content): replace the placeholders
/// with the real store listing, support address and legal pages.
abstract final class ExternalLinks {
  static final support = Uri(
    scheme: 'mailto',
    path: 'support@halden.app',
    queryParameters: {'subject': 'Halden support'},
  );
  static final rate = Uri.parse('https://halden.app/rate');
  static final privacyPolicy = Uri.parse('https://halden.app/privacy');
  static final terms = Uri.parse('https://halden.app/terms');
  static final website = Uri.parse('https://halden.app');
  static final manageSubscription = Uri.parse('https://halden.app/manage-subscription');
}

/// Opens [uri] in the system handler. Returns false when nothing can open it.
Future<bool> openExternal(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}
