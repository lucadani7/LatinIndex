import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hu'),
    Locale('it'),
    Locale('nb'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('tr'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LatinIndex'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cultural Atlas & Rhythm Laboratory'**
  String get appSubtitle;

  /// No description provided for @navAtlas.
  ///
  /// In en, this message translates to:
  /// **'Atlas'**
  String get navAtlas;

  /// No description provided for @navRhythmLab.
  ///
  /// In en, this message translates to:
  /// **'Rhythm Lab'**
  String get navRhythmLab;

  /// No description provided for @navCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get navCompare;

  /// No description provided for @navArtists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get navArtists;

  /// No description provided for @filterRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get filterRegion;

  /// No description provided for @filterAllRegions.
  ///
  /// In en, this message translates to:
  /// **'All Regions'**
  String get filterAllRegions;

  /// No description provided for @regionCaribbean.
  ///
  /// In en, this message translates to:
  /// **'Caribbean'**
  String get regionCaribbean;

  /// No description provided for @regionColombia.
  ///
  /// In en, this message translates to:
  /// **'Colombia'**
  String get regionColombia;

  /// No description provided for @regionBrazil.
  ///
  /// In en, this message translates to:
  /// **'Brazil'**
  String get regionBrazil;

  /// No description provided for @regionMexico.
  ///
  /// In en, this message translates to:
  /// **'Mexico'**
  String get regionMexico;

  /// No description provided for @regionRioDeLaPlata.
  ///
  /// In en, this message translates to:
  /// **'Río de la Plata'**
  String get regionRioDeLaPlata;

  /// No description provided for @regionSpain.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get regionSpain;

  /// No description provided for @filterDecade.
  ///
  /// In en, this message translates to:
  /// **'Era up to'**
  String get filterDecade;

  /// No description provided for @allDecades.
  ///
  /// In en, this message translates to:
  /// **'All Eras (1930s–2020s)'**
  String get allDecades;

  /// No description provided for @noSubgenresMatch.
  ///
  /// In en, this message translates to:
  /// **'No archived subgenres match the current region and decade filter.'**
  String get noSubgenresMatch;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @culturalContextLabel.
  ///
  /// In en, this message translates to:
  /// **'Cultural Context'**
  String get culturalContextLabel;

  /// No description provided for @featuredArtistsLabel.
  ///
  /// In en, this message translates to:
  /// **'Featured Artists'**
  String get featuredArtistsLabel;

  /// No description provided for @openInRhythmLab.
  ///
  /// In en, this message translates to:
  /// **'Open in Rhythm Lab'**
  String get openInRhythmLab;

  /// No description provided for @bpmLabel.
  ///
  /// In en, this message translates to:
  /// **'BPM'**
  String get bpmLabel;

  /// No description provided for @timeSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Signature'**
  String get timeSignatureLabel;

  /// No description provided for @rhythmicDnaLabel.
  ///
  /// In en, this message translates to:
  /// **'Rhythmic DNA'**
  String get rhythmicDnaLabel;

  /// No description provided for @beatCounterLabel.
  ///
  /// In en, this message translates to:
  /// **'Beat Counter'**
  String get beatCounterLabel;

  /// No description provided for @startPulse.
  ///
  /// In en, this message translates to:
  /// **'Start Pulse'**
  String get startPulse;

  /// No description provided for @stopPulse.
  ///
  /// In en, this message translates to:
  /// **'Stop Pulse'**
  String get stopPulse;

  /// No description provided for @coreInstrumentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Core Instruments'**
  String get coreInstrumentsLabel;

  /// No description provided for @instrumentToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Tap instruments to isolate or mute layers in the mix diagram.'**
  String get instrumentToggleHint;

  /// No description provided for @coreLayer.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get coreLayer;

  /// No description provided for @supportingLayer.
  ///
  /// In en, this message translates to:
  /// **'Layer'**
  String get supportingLayer;

  /// No description provided for @activeLayer.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeLayer;

  /// No description provided for @mutedLayer.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get mutedLayer;

  /// No description provided for @listenFullTrack.
  ///
  /// In en, this message translates to:
  /// **'Listen Full Track'**
  String get listenFullTrack;

  /// No description provided for @preview30s.
  ///
  /// In en, this message translates to:
  /// **'30s Preview'**
  String get preview30s;

  /// No description provided for @stopPreview.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopPreview;

  /// No description provided for @loadingPreview.
  ///
  /// In en, this message translates to:
  /// **'Fetching preview...'**
  String get loadingPreview;

  /// No description provided for @previewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get previewUnavailable;

  /// No description provided for @openInSonglink.
  ///
  /// In en, this message translates to:
  /// **'Songlink (Universal)'**
  String get openInSonglink;

  /// No description provided for @openInAppleMusic.
  ///
  /// In en, this message translates to:
  /// **'Apple Music Search'**
  String get openInAppleMusic;

  /// No description provided for @openInYouTube.
  ///
  /// In en, this message translates to:
  /// **'YouTube Search'**
  String get openInYouTube;

  /// No description provided for @compareSubgenreA.
  ///
  /// In en, this message translates to:
  /// **'Subgenre A'**
  String get compareSubgenreA;

  /// No description provided for @compareSubgenreB.
  ///
  /// In en, this message translates to:
  /// **'Subgenre B'**
  String get compareSubgenreB;

  /// No description provided for @originLabel.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get originLabel;

  /// No description provided for @eraLabel.
  ///
  /// In en, this message translates to:
  /// **'Era'**
  String get eraLabel;

  /// No description provided for @rhythmicFeelLabel.
  ///
  /// In en, this message translates to:
  /// **'Rhythmic Feel'**
  String get rhythmicFeelLabel;

  /// No description provided for @essentialTracksLabel.
  ///
  /// In en, this message translates to:
  /// **'Essential Tracks'**
  String get essentialTracksLabel;

  /// No description provided for @editorialProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Editorial Profile'**
  String get editorialProfileLabel;

  /// No description provided for @selectSubgenrePrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a subgenre to inspect its cultural coordinates and rhythmic anatomy.'**
  String get selectSubgenrePrompt;

  /// No description provided for @selectArtistPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select an artist to read their editorial dossier and listen to essential tracks.'**
  String get selectArtistPrompt;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @toggleThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch Archival Paper / Warm Charcoal'**
  String get toggleThemeTooltip;

  /// No description provided for @testBothRhythms.
  ///
  /// In en, this message translates to:
  /// **'Test Both Rhythms'**
  String get testBothRhythms;

  /// No description provided for @stopRhythm.
  ///
  /// In en, this message translates to:
  /// **'Stop Rhythm'**
  String get stopRhythm;

  /// No description provided for @artistsYearsNote.
  ///
  /// In en, this message translates to:
  /// **'Years indicate career debut (and year of passing, where applicable), not birth year.'**
  String get artistsYearsNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'hu',
    'it',
    'nb',
    'pt',
    'ro',
    'ru',
    'tr',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hu':
      return AppLocalizationsHu();
    case 'it':
      return AppLocalizationsIt();
    case 'nb':
      return AppLocalizationsNb();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
