import 'package:app_shell/app_shell.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Also in the stores' forms (`store/`). The page is in the
/// shaar-hayichud-sections repository.
final privacyPolicy = Uri.parse(
  'https://www.shaarhayichudresources.com/privacy/',
);

String appName(AppLocalizations words) =>
    words.pick(en: 'Shaar HaYichud', he: 'שער היחוד');

void showShaarHayichudAbout(BuildContext context) => showAboutDialog(
  context: context,
  applicationName: appName(context.l10n),
  children: [PrivacyPolicyButton(privacyPolicy)],
);
