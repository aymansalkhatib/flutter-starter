import 'package:flutter/widgets.dart';
import 'package:flutter_starter/core/l10n/gen/app_localizations.dart';

export 'package:flutter_starter/core/l10n/gen/app_localizations.dart';

/// `context.l10n.signInTitle`: the only way widgets read user-facing text.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
