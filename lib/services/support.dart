import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// The page where players can ask for help. The store page links to the same
/// site.
abstract interface class Support {
  static const host = 'sudenurkazan.com.tr';

  /// Whether the page opened.
  Future<bool> open();
}

class WebSupport implements Support {
  const WebSupport();

  static final _page = Uri.https(
    Support.host,
    '/',
  ).replace(fragment: 'iletisim');

  @override
  Future<bool> open() async {
    try {
      return await launchUrl(_page, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('Could not open the support page: $error');
      return false;
    }
  }
}
