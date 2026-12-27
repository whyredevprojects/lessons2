import 'package:flutter/services.dart' show PlatformException;
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an app's privacy [policy], for its About: Google Play wants it linked
/// in the app as well as in the store. The address is on the button, for a
/// device with no browser to open it.
class PrivacyPolicyButton extends StatelessWidget {
  const PrivacyPolicyButton(this.policy, {super.key});

  final Uri policy;

  @override
  Widget build(BuildContext context) {
    final path = policy.path.replaceFirst(RegExp(r'/$'), '');
    return TextButton(
      onPressed: () async {
        try {
          await launchUrl(policy, mode: LaunchMode.externalApplication);
        } on PlatformException {
          // No browser.
        }
      },
      child: Text(context.l10n.privacyPolicy(ltr('${policy.host}$path'))),
    );
  }
}
