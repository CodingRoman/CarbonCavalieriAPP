import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_sv.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('nl'),
    Locale('sv'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @webseite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get webseite;

  /// No description provided for @tankrechner.
  ///
  /// In en, this message translates to:
  /// **'Tank Calculator'**
  String get tankrechner;

  /// No description provided for @wetter.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get wetter;

  /// No description provided for @impressum.
  ///
  /// In en, this message translates to:
  /// **'Imprint'**
  String get impressum;

  /// No description provided for @datenschutz.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get datenschutz;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @dutch.
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get dutch;

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get italian;

  /// No description provided for @swedish.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get swedish;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @homeTrack.
  ///
  /// In en, this message translates to:
  /// **'Home track'**
  String get homeTrack;

  /// No description provided for @enterHomeTrack.
  ///
  /// In en, this message translates to:
  /// **'Where is your home track?'**
  String get enterHomeTrack;

  /// No description provided for @tankVolume.
  ///
  /// In en, this message translates to:
  /// **'Tank volume (ccm)'**
  String get tankVolume;

  /// No description provided for @restAmount.
  ///
  /// In en, this message translates to:
  /// **'Remaining amount (ccm)'**
  String get restAmount;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get seconds;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @maxDrivingTime.
  ///
  /// In en, this message translates to:
  /// **'Maximum driving time'**
  String get maxDrivingTime;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields correctly'**
  String get fillAllFields;

  /// No description provided for @restMustBeSmaller.
  ///
  /// In en, this message translates to:
  /// **'Remaining amount must be less than tank volume'**
  String get restMustBeSmaller;

  /// No description provided for @invalidValues.
  ///
  /// In en, this message translates to:
  /// **'Invalid values'**
  String get invalidValues;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @raceMode.
  ///
  /// In en, this message translates to:
  /// **'Race Mode'**
  String get raceMode;

  /// No description provided for @enterLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter location...'**
  String get enterLocation;

  /// No description provided for @pleaseEnterLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a location'**
  String get pleaseEnterLocation;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Location not found'**
  String get locationNotFound;

  /// No description provided for @errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading'**
  String get errorLoading;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get networkError;

  /// No description provided for @apiKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'API key invalid'**
  String get apiKeyInvalid;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @rain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get rain;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get wind;

  /// No description provided for @setupSheet.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get setupSheet;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @newSetup.
  ///
  /// In en, this message translates to:
  /// **'New Setup'**
  String get newSetup;

  /// No description provided for @trackConditions.
  ///
  /// In en, this message translates to:
  /// **'Track Conditions'**
  String get trackConditions;

  /// No description provided for @drivetrain.
  ///
  /// In en, this message translates to:
  /// **'Drivetrain'**
  String get drivetrain;

  /// No description provided for @diffOil.
  ///
  /// In en, this message translates to:
  /// **'Diff Oil'**
  String get diffOil;

  /// No description provided for @tires.
  ///
  /// In en, this message translates to:
  /// **'Tires'**
  String get tires;

  /// No description provided for @frontShocks.
  ///
  /// In en, this message translates to:
  /// **'Front Shocks'**
  String get frontShocks;

  /// No description provided for @rearShocks.
  ///
  /// In en, this message translates to:
  /// **'Rear Shocks'**
  String get rearShocks;

  /// No description provided for @brakeBalance.
  ///
  /// In en, this message translates to:
  /// **'Brake Balance'**
  String get brakeBalance;

  /// No description provided for @rideHeight.
  ///
  /// In en, this message translates to:
  /// **'Ride Height'**
  String get rideHeight;

  /// No description provided for @toe.
  ///
  /// In en, this message translates to:
  /// **'Toe'**
  String get toe;

  /// No description provided for @camber.
  ///
  /// In en, this message translates to:
  /// **'Camber'**
  String get camber;

  /// No description provided for @staticCastor.
  ///
  /// In en, this message translates to:
  /// **'Static Cast'**
  String get staticCastor;

  /// No description provided for @springRate.
  ///
  /// In en, this message translates to:
  /// **'Spring Rate'**
  String get springRate;

  /// No description provided for @spring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get spring;

  /// No description provided for @sizeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get sizeOpen;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeTight.
  ///
  /// In en, this message translates to:
  /// **'Tight'**
  String get sizeTight;

  /// No description provided for @tractionHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get tractionHigh;

  /// No description provided for @tractionMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tractionMedium;

  /// No description provided for @tractionLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tractionLow;

  /// No description provided for @surfaceSmooth.
  ///
  /// In en, this message translates to:
  /// **'Smooth'**
  String get surfaceSmooth;

  /// No description provided for @surfaceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get surfaceMedium;

  /// No description provided for @surfaceBumpy.
  ///
  /// In en, this message translates to:
  /// **'Bumpy'**
  String get surfaceBumpy;

  /// No description provided for @nitro.
  ///
  /// In en, this message translates to:
  /// **'Nitro'**
  String get nitro;

  /// No description provided for @electric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get electric;

  /// No description provided for @soft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get soft;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @option.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get option;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @long.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get long;

  /// No description provided for @short.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get short;

  /// No description provided for @weightFront.
  ///
  /// In en, this message translates to:
  /// **'Weight Front (g)'**
  String get weightFront;

  /// No description provided for @weightRear.
  ///
  /// In en, this message translates to:
  /// **'Weight Rear (g)'**
  String get weightRear;

  /// No description provided for @droop.
  ///
  /// In en, this message translates to:
  /// **'Droop'**
  String get droop;

  /// No description provided for @swayBar.
  ///
  /// In en, this message translates to:
  /// **'Sway Bar'**
  String get swayBar;

  /// No description provided for @upperLink.
  ///
  /// In en, this message translates to:
  /// **'Upper Link'**
  String get upperLink;

  /// No description provided for @upperLinkPosition.
  ///
  /// In en, this message translates to:
  /// **'Upper Link Position'**
  String get upperLinkPosition;

  /// No description provided for @lowerLink.
  ///
  /// In en, this message translates to:
  /// **'Lower Link'**
  String get lowerLink;

  /// No description provided for @kickup.
  ///
  /// In en, this message translates to:
  /// **'Kickup'**
  String get kickup;

  /// No description provided for @antiSquat.
  ///
  /// In en, this message translates to:
  /// **'Anti Squat'**
  String get antiSquat;

  /// No description provided for @top.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get top;

  /// No description provided for @bottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get bottom;

  /// No description provided for @sizeMm.
  ///
  /// In en, this message translates to:
  /// **'Size (mm)'**
  String get sizeMm;

  /// No description provided for @frontUpperArm.
  ///
  /// In en, this message translates to:
  /// **'Front Upper Arm'**
  String get frontUpperArm;

  /// No description provided for @frontLowerArm.
  ///
  /// In en, this message translates to:
  /// **'Front Lower Arm'**
  String get frontLowerArm;

  /// No description provided for @rearLowerArm.
  ///
  /// In en, this message translates to:
  /// **'Rear Lower Arm'**
  String get rearLowerArm;

  /// No description provided for @ultraHard.
  ///
  /// In en, this message translates to:
  /// **'UH'**
  String get ultraHard;

  /// No description provided for @softShort.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get softShort;

  /// No description provided for @compression.
  ///
  /// In en, this message translates to:
  /// **'Compression'**
  String get compression;

  /// No description provided for @rebound.
  ///
  /// In en, this message translates to:
  /// **'Rebound'**
  String get rebound;

  /// No description provided for @antiRollBar.
  ///
  /// In en, this message translates to:
  /// **'Anti Roll Bar'**
  String get antiRollBar;

  /// No description provided for @preload.
  ///
  /// In en, this message translates to:
  /// **'Preload'**
  String get preload;

  /// No description provided for @power.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get power;

  /// No description provided for @brake.
  ///
  /// In en, this message translates to:
  /// **'Brake'**
  String get brake;

  /// No description provided for @aerodynamics.
  ///
  /// In en, this message translates to:
  /// **'Aerodynamics'**
  String get aerodynamics;

  /// No description provided for @frontWing.
  ///
  /// In en, this message translates to:
  /// **'Front Wing'**
  String get frontWing;

  /// No description provided for @rearWing.
  ///
  /// In en, this message translates to:
  /// **'Rear Wing'**
  String get rearWing;

  /// No description provided for @frontDiff.
  ///
  /// In en, this message translates to:
  /// **'Front Diff'**
  String get frontDiff;

  /// No description provided for @middleDiff.
  ///
  /// In en, this message translates to:
  /// **'Middle Diff'**
  String get middleDiff;

  /// No description provided for @rearDiff.
  ///
  /// In en, this message translates to:
  /// **'Rear Diff'**
  String get rearDiff;

  /// No description provided for @engineBrake.
  ///
  /// In en, this message translates to:
  /// **'Engine Brake'**
  String get engineBrake;

  /// No description provided for @clutch.
  ///
  /// In en, this message translates to:
  /// **'Clutch'**
  String get clutch;

  /// No description provided for @optionParts.
  ///
  /// In en, this message translates to:
  /// **'Option Parts'**
  String get optionParts;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @traction.
  ///
  /// In en, this message translates to:
  /// **'Traction'**
  String get traction;

  /// No description provided for @surface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get surface;

  /// No description provided for @frontSuspension.
  ///
  /// In en, this message translates to:
  /// **'Front Suspension'**
  String get frontSuspension;

  /// No description provided for @rearSuspension.
  ///
  /// In en, this message translates to:
  /// **'Rear Suspension'**
  String get rearSuspension;

  /// No description provided for @bodyAndWing.
  ///
  /// In en, this message translates to:
  /// **'Body & Wing'**
  String get bodyAndWing;

  /// No description provided for @wheelbase.
  ///
  /// In en, this message translates to:
  /// **'Wheelbase'**
  String get wheelbase;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @topMount.
  ///
  /// In en, this message translates to:
  /// **'Top Mount'**
  String get topMount;

  /// No description provided for @bottomMount.
  ///
  /// In en, this message translates to:
  /// **'Bottom Mount'**
  String get bottomMount;

  /// No description provided for @outer.
  ///
  /// In en, this message translates to:
  /// **'Outer'**
  String get outer;

  /// No description provided for @inner.
  ///
  /// In en, this message translates to:
  /// **'Inner'**
  String get inner;

  /// No description provided for @saveSetup.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveSetup;

  /// No description provided for @loadSetup.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get loadSetup;

  /// No description provided for @exportSetup.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportSetup;

  /// No description provided for @importSetup.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importSetup;

  /// No description provided for @setupSaved.
  ///
  /// In en, this message translates to:
  /// **'Setup saved'**
  String get setupSaved;

  /// No description provided for @setupLoaded.
  ///
  /// In en, this message translates to:
  /// **'Setup loaded'**
  String get setupLoaded;

  /// No description provided for @setupExported.
  ///
  /// In en, this message translates to:
  /// **'Setup exported'**
  String get setupExported;

  /// No description provided for @setupImported.
  ///
  /// In en, this message translates to:
  /// **'Setup imported'**
  String get setupImported;

  /// No description provided for @deleteSetup.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteSetup;

  /// No description provided for @noSetups.
  ///
  /// In en, this message translates to:
  /// **'No setups available'**
  String get noSetups;

  /// No description provided for @setupName.
  ///
  /// In en, this message translates to:
  /// **'Setup Name'**
  String get setupName;

  /// No description provided for @ackerman.
  ///
  /// In en, this message translates to:
  /// **'Ackerman'**
  String get ackerman;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @setTime.
  ///
  /// In en, this message translates to:
  /// **'Set Time'**
  String get setTime;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @alarm.
  ///
  /// In en, this message translates to:
  /// **'ALARM!'**
  String get alarm;

  /// No description provided for @stopAlarm.
  ///
  /// In en, this message translates to:
  /// **'Stop Alarm'**
  String get stopAlarm;

  /// No description provided for @restartTimer.
  ///
  /// In en, this message translates to:
  /// **'Restart Timer'**
  String get restartTimer;

  /// No description provided for @stopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get stopwatch;

  /// No description provided for @saveToTankrechner.
  ///
  /// In en, this message translates to:
  /// **'Save to Tankrechner'**
  String get saveToTankrechner;

  /// No description provided for @savedToTankrechner.
  ///
  /// In en, this message translates to:
  /// **'saved to Tankrechner'**
  String get savedToTankrechner;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @motor.
  ///
  /// In en, this message translates to:
  /// **'Motor'**
  String get motor;

  /// No description provided for @esc.
  ///
  /// In en, this message translates to:
  /// **'ESC'**
  String get esc;

  /// No description provided for @reso.
  ///
  /// In en, this message translates to:
  /// **'Reso'**
  String get reso;

  /// No description provided for @motorGear.
  ///
  /// In en, this message translates to:
  /// **'Motor Gear'**
  String get motorGear;

  /// No description provided for @spurGear.
  ///
  /// In en, this message translates to:
  /// **'Spur Gear'**
  String get spurGear;

  /// No description provided for @front.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get front;

  /// No description provided for @center.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get center;

  /// No description provided for @rear.
  ///
  /// In en, this message translates to:
  /// **'Rear'**
  String get rear;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @foam.
  ///
  /// In en, this message translates to:
  /// **'Foam'**
  String get foam;

  /// No description provided for @cap.
  ///
  /// In en, this message translates to:
  /// **'Cap'**
  String get cap;

  /// No description provided for @material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @oil.
  ///
  /// In en, this message translates to:
  /// **'Oil'**
  String get oil;

  /// No description provided for @pistons.
  ///
  /// In en, this message translates to:
  /// **'Pistons'**
  String get pistons;

  /// No description provided for @spacer.
  ///
  /// In en, this message translates to:
  /// **'Spacer'**
  String get spacer;

  /// No description provided for @camberLink.
  ///
  /// In en, this message translates to:
  /// **'Camber Link'**
  String get camberLink;

  /// No description provided for @shockLength.
  ///
  /// In en, this message translates to:
  /// **'Shock Length'**
  String get shockLength;

  /// No description provided for @damping.
  ///
  /// In en, this message translates to:
  /// **'Damping'**
  String get damping;

  /// No description provided for @shocks.
  ///
  /// In en, this message translates to:
  /// **'Shocks'**
  String get shocks;

  /// No description provided for @impressumContent.
  ///
  /// In en, this message translates to:
  /// **'IMPRINT\n\nInformation according to § 5 DDG\nHappyDandelion Softwaremanufaktur\nRoman Buske\nAm Heidchen 24\n56316 Raubach\nGermany\n\nContact\nE-Mail: roman@happydandelion.net\nPhone: +49 (0) 176 22663590\n\nVAT ID\nVAT identification number according to § 27 a VAT Act:\nDE454571724\n\nResponsible for content according to § 18 Abs. 2 MStV\nRC Carbon Cavalieri\nAm Kalkofen 14\n86980 Ingenried\nRepresented by\nThomas Rößle\n\nLiability for content\nAs a service provider, we are responsible for our own content in this app according to the general laws. According to §§ 8 to 10 DDG, we as a service provider are not obligated to monitor transmitted or stored external information or to investigate circumstances that indicate illegal activity.\n\nObligations to remove or block the use of information according to general laws remain unaffected. However, liability in this regard is only possible from the time we become aware of a specific legal violation. If we become aware of such legal violations, we will remove this content immediately.'**
  String get impressumContent;

  /// No description provided for @datenschutzContent.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY\n\nData protection\nWe take the protection of your personal data very seriously. This privacy policy explains which data we collect, how we use it and which rights you have.\n\nResponsible entity\nHappyDandelion Softwaremanufaktur\nRoman Buske\nAm Heidchen 24\n56316 Raubach\nE-Mail: roman@happydandelion.net\n\nData collection and processing\nThis app processes personal data only to the extent necessary for the provided functions.\n\nSetup data\nAll setup data (vehicle settings, track information, notes) is stored exclusively locally on your device. This data is not transmitted to third parties. You can view, export or delete this data at any time within the app.\n\nWeather data\nThe app retrieves current weather data from an external weather service. For this purpose, the location you enter (city name) is transmitted to the weather service. You can optionally use GPS to use your current location for weather. GPS usage only occurs at your request and is not used automatically in the background. Weather data is not stored permanently.\n\nNo user accounts are created.\n\nGeneral information\nWe would like to point out that data transmission over the internet can have security gaps. A complete protection of data against access by third parties is not possible.\n\nWithdrawal of consent\nIf data processing is based on your consent, you can withdraw this consent at any time. The legality of the data processing carried out until the withdrawal remains unaffected by the withdrawal.'**
  String get datenschutzContent;

  /// No description provided for @onboardingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Onboarding completed'**
  String get onboardingCompleted;

  /// No description provided for @selectLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get selectLanguageHint;

  /// No description provided for @appFeatures.
  ///
  /// In en, this message translates to:
  /// **'App Features'**
  String get appFeatures;

  /// No description provided for @appFeatureDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover all features of your RC Carbon Cavalieri app'**
  String get appFeatureDescription;

  /// No description provided for @featureTimerDesc.
  ///
  /// In en, this message translates to:
  /// **'Timer & stopwatch with background support'**
  String get featureTimerDesc;

  /// No description provided for @featureTankrechnerDesc.
  ///
  /// In en, this message translates to:
  /// **'Calculate your maximum driving time'**
  String get featureTankrechnerDesc;

  /// No description provided for @featureWetterDesc.
  ///
  /// In en, this message translates to:
  /// **'Weather at your home track'**
  String get featureWetterDesc;

  /// No description provided for @featureSetupDesc.
  ///
  /// In en, this message translates to:
  /// **'Save and manage your setups'**
  String get featureSetupDesc;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcomeTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using the app! Use code WELCOMEAPP on your next purchase and save 5%!'**
  String get welcomeMessage;

  /// No description provided for @save5Percent.
  ///
  /// In en, this message translates to:
  /// **'Save 5%'**
  String get save5Percent;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @vehicleBrand.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Brand'**
  String get vehicleBrand;

  /// No description provided for @selectVehicleBrand.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle brand'**
  String get selectVehicleBrand;

  /// No description provided for @camberMeasure.
  ///
  /// In en, this message translates to:
  /// **'Camber Measurement'**
  String get camberMeasure;

  /// No description provided for @camberInstructions.
  ///
  /// In en, this message translates to:
  /// **'Hold the device vertically against the axle to measure camber'**
  String get camberInstructions;

  /// No description provided for @calibrate.
  ///
  /// In en, this message translates to:
  /// **'Calibrate'**
  String get calibrate;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @firstStartPopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to RC Carbon Cavalieri!'**
  String get firstStartPopupTitle;

  /// No description provided for @firstStartPopupMessage.
  ///
  /// In en, this message translates to:
  /// **'Great that you downloaded the app!\n\nAs a thank you, you get 10% discount on your next order. Just use the code:\n\nWELCOMEAPP'**
  String get firstStartPopupMessage;

  /// No description provided for @firstStartPopupButton.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get firstStartPopupButton;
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
    'it',
    'nl',
    'sv',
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
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
