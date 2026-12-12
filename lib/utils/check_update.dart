import 'package:lingoshelf/utils/env_var.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> checkUpdate(bool manualCheck) async {
  if (!manualCheck || !EnvVar.enableCheckUpdate) return;
  await launchUrl(
    Uri.parse('https://github.com/seihn2/lingoshelf/releases'),
    mode: LaunchMode.externalApplication,
  );
}
