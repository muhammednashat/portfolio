import 'package:url_launcher/url_launcher.dart';

Future<void> openLink(String url) async {
  final isAbsolute = url.startsWith('http') || url.startsWith('mailto:');
  final uri = isAbsolute ? Uri.parse(url) : Uri.base.resolve(url);
  await launchUrl(
    uri,
    webOnlyWindowName: url.startsWith('mailto:') ? '_self' : '_blank',
  );
}
