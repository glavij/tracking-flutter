import 'dart:ui';

import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.locale);
  final Locale locale;

  bool get isEnglish => locale.languageCode == 'en';
  String pick(String de, String en) => isEnglish ? en : de;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context));

  static AppStrings get device {
    final language = PlatformDispatcher.instance.locale.languageCode;
    return AppStrings(Locale(language == 'en' ? 'en' : 'de'));
  }

  String get welcomeBack => pick('Willkommen zurück', 'Welcome back');
  String get loginIntro => pick(
    'Melden Sie sich an, um Ihre Schicht zu starten.',
    'Sign in to start your shift and stay connected.',
  );
  String get username => pick('Benutzername', 'Username');
  String get password => pick('Passwort', 'Password');
  String get enterUsername =>
      pick('Benutzernamen eingeben', 'Enter your username');
  String get enterPassword => pick('Passwort eingeben', 'Enter your password');
  String get signIn => pick('Anmelden', 'Sign in');
  String get assignedUsername => pick(
    'Verwenden Sie den von Ihrem Administrator vergebenen Benutzernamen.',
    'Use the username assigned by your administrator.',
  );
  String hello(String name) => pick('Hallo, $name', 'Hello, $name');
  String get signOut => pick('Abmelden', 'Sign out');
  String get offline => pick('OFFLINE', 'OFFLINE');
  String get tracking => pick('TRACKING', 'TRACKING');
  String get activeShift =>
      pick('Ihre Schicht ist aktiv', 'Your shift is active');
  String get ready =>
      pick('Bereit für Ihre nächste Schicht?', 'Ready for your next shift?');
  String get activeHint => pick(
    'Der Standort wird sicher übertragen, solange die App geöffnet ist.',
    'Location is sent securely while this app stays open.',
  );
  String get readyHint => pick(
    'Drücken Sie Start, wenn Sie bereit sind.',
    'Press Start shift when you are ready to begin.',
  );
  String get gpsStatus => pick('GPS-Status', 'GPS status');
  String get lastLocation => pick('Letzter Standort', 'Last location');
  String get startShift => pick('Schicht starten', 'Start shift');
  String get stopShift => pick('Schicht beenden', 'Stop shift');
  String get checking => pick('Wird geprüft…', 'Checking…');
  String get notStarted => pick('Nicht gestartet', 'Not started');
  String get unavailable => pick('Nicht verfügbar', 'Unavailable');
  String get sessionActive => pick('Schicht aktiv', 'Session active');
  String get requestingPermission =>
      pick('Berechtigung wird angefragt…', 'Requesting permission…');
  String get waitingGps => pick('Warte auf GPS…', 'Waiting for GPS…');
  String get gpsActive => pick('GPS aktiv', 'GPS active');
  String get stopping => pick('Wird beendet…', 'Stopping…');
  String get stopped => pick('Beendet', 'Stopped');
  String get stopFailed => pick('Beenden fehlgeschlagen', 'Stop failed');
  String get sendFailed =>
      pick('Senden fehlgeschlagen – neuer Versuch', 'Send failed — retrying');
  String get locationDisabled => pick(
    'Aktivieren Sie die Standortdienste und versuchen Sie es erneut.',
    'Turn on Location Services and try again.',
  );
  String get permissionDenied => pick(
    'Standortberechtigung wurde abgelehnt.',
    'Location permission was denied.',
  );
  String get permissionForever => pick(
    'Aktivieren Sie die Standortberechtigung in den Geräteeinstellungen.',
    'Location permission is disabled. Enable it in device settings.',
  );
}
