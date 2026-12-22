import 'package:url_launcher/url_launcher.dart';

/// Anilist never plays video itself; every external action leaves the app.
Future<void> openExternal(String? url) async {
  if (url == null || url.isEmpty) return;
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
