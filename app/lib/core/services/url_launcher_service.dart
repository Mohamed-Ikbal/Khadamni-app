import 'package:url_launcher/url_launcher.dart';

/// The only place that calls the `url_launcher` plugin. Opens [uri] in another app
/// (for example the PDF viewer) and returns `false` when nothing could open it.
class UrlLauncherService {
  const UrlLauncherService();

  Future<bool> openExternal(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
