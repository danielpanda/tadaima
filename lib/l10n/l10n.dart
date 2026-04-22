import 'package:flutter/widgets.dart';
import 'package:tadaima/l10n/gen/app_localizations.dart';

export 'package:tadaima/l10n/gen/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
