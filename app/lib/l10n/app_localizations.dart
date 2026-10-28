import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Ganpan'**
  String get appTitle;

  /// No description provided for @tabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// No description provided for @tabCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get tabCamera;

  /// No description provided for @tabDeck.
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get tabDeck;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// 아직 만들지 않은 화면의 자리 표시 문구
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @qPlace.
  ///
  /// In en, this message translates to:
  /// **'What kind of place is this?'**
  String get qPlace;

  /// No description provided for @qSign.
  ///
  /// In en, this message translates to:
  /// **'What does this sign mean?'**
  String get qSign;

  /// No description provided for @tapFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to flip'**
  String get tapFlip;

  /// No description provided for @spotted.
  ///
  /// In en, this message translates to:
  /// **'Spotted on your trip —'**
  String get spotted;

  /// No description provided for @howSay.
  ///
  /// In en, this message translates to:
  /// **'How to say it'**
  String get howSay;

  /// No description provided for @said.
  ///
  /// In en, this message translates to:
  /// **'Written {kw}, said [{pr}]'**
  String said(String kw, String pr);

  /// No description provided for @againBtn.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get againBtn;

  /// No description provided for @gotBtn.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotBtn;

  /// No description provided for @round.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get round;

  /// No description provided for @toDest.
  ///
  /// In en, this message translates to:
  /// **'To {x}'**
  String toDest(String x);

  /// No description provided for @say.
  ///
  /// In en, this message translates to:
  /// **'Say it here'**
  String get say;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @stampGot.
  ///
  /// In en, this message translates to:
  /// **'GOT IT'**
  String get stampGot;

  /// No description provided for @stampAgain.
  ///
  /// In en, this message translates to:
  /// **'AGAIN'**
  String get stampAgain;

  /// No description provided for @stampNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get stampNext;

  /// No description provided for @deviceVoice.
  ///
  /// In en, this message translates to:
  /// **'Device voice for now (studio voice coming soon)'**
  String get deviceVoice;

  /// No description provided for @allCaught.
  ///
  /// In en, this message translates to:
  /// **'All caught up for now'**
  String get allCaught;

  /// No description provided for @routeMap.
  ///
  /// In en, this message translates to:
  /// **'Route map'**
  String get routeMap;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get filter;

  /// No description provided for @doneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nice work'**
  String get doneTitle;

  /// No description provided for @nextFlight.
  ///
  /// In en, this message translates to:
  /// **'Next flight'**
  String get nextFlight;

  /// No description provided for @retry3.
  ///
  /// In en, this message translates to:
  /// **'Retry for ★★★'**
  String get retry3;

  /// No description provided for @flyAgain.
  ///
  /// In en, this message translates to:
  /// **'Fly again'**
  String get flyAgain;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrived;

  /// No description provided for @stopNo.
  ///
  /// In en, this message translates to:
  /// **'Stop {n}'**
  String stopNo(String n);

  /// No description provided for @nextStop.
  ///
  /// In en, this message translates to:
  /// **'Next stop · {n}'**
  String nextStop(String n);

  /// No description provided for @cleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get cleared;

  /// No description provided for @flyTo.
  ///
  /// In en, this message translates to:
  /// **'Fly to {x}'**
  String flyTo(String x);

  /// No description provided for @continueTo.
  ///
  /// In en, this message translates to:
  /// **'Back to {x}'**
  String continueTo(String x);

  /// No description provided for @roundSigns.
  ///
  /// In en, this message translates to:
  /// **'Round {n} · {k} signs'**
  String roundSigns(String n, int k);

  /// No description provided for @scopeAll.
  ///
  /// In en, this message translates to:
  /// **'All cards'**
  String get scopeAll;

  /// No description provided for @scopeFavs.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get scopeFavs;

  /// No description provided for @scopeStreet.
  ///
  /// In en, this message translates to:
  /// **'My Street'**
  String get scopeStreet;

  /// No description provided for @scopeEssentials.
  ///
  /// In en, this message translates to:
  /// **'Travel essentials'**
  String get scopeEssentials;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @myRoute.
  ///
  /// In en, this message translates to:
  /// **'My route'**
  String get myRoute;

  /// No description provided for @tripKick.
  ///
  /// In en, this message translates to:
  /// **'Korea trip · {n} stops'**
  String tripKick(int n);

  /// No description provided for @nextTag.
  ///
  /// In en, this message translates to:
  /// **'Next flight'**
  String get nextTag;

  /// No description provided for @arrivedTag.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrivedTag;

  /// No description provided for @firstTry.
  ///
  /// In en, this message translates to:
  /// **'right first try'**
  String get firstTry;

  /// No description provided for @visa.
  ///
  /// In en, this message translates to:
  /// **'Visa'**
  String get visa;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @playPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Play pronunciation'**
  String get playPronunciation;

  /// No description provided for @playSentence.
  ///
  /// In en, this message translates to:
  /// **'Play sentence'**
  String get playSentence;

  /// No description provided for @deviceVoiceShort.
  ///
  /// In en, this message translates to:
  /// **'Device voice'**
  String get deviceVoiceShort;

  /// No description provided for @noKoreanVoice.
  ///
  /// In en, this message translates to:
  /// **'No Korean voice on this device. Add one in Android Settings → Text-to-speech.'**
  String get noKoreanVoice;

  /// No description provided for @tripComplete.
  ///
  /// In en, this message translates to:
  /// **'Trip complete'**
  String get tripComplete;

  /// No description provided for @tripDoneD.
  ///
  /// In en, this message translates to:
  /// **'All {n} stops · ★ {s}'**
  String tripDoneD(int n, int s);

  /// No description provided for @freeTravel.
  ///
  /// In en, this message translates to:
  /// **'Free travel'**
  String get freeTravel;

  /// No description provided for @chooseNext.
  ///
  /// In en, this message translates to:
  /// **'Choose your next stop'**
  String get chooseNext;

  /// No description provided for @freeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any stop on the map to fly there.'**
  String get freeHint;

  /// No description provided for @chooseStop.
  ///
  /// In en, this message translates to:
  /// **'Choose any stop'**
  String get chooseStop;

  /// No description provided for @finishFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish this round first'**
  String get finishFirst;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get newBadge;

  /// No description provided for @newStops.
  ///
  /// In en, this message translates to:
  /// **'{n} new stops added'**
  String newStops(int n);

  /// No description provided for @stopShort.
  ///
  /// In en, this message translates to:
  /// **'STOP'**
  String get stopShort;

  /// No description provided for @lang.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get lang;

  /// No description provided for @visitQ2.
  ///
  /// In en, this message translates to:
  /// **'Trips to Korea'**
  String get visitQ2;

  /// No description provided for @visitD2.
  ///
  /// In en, this message translates to:
  /// **'Decides which signs come first'**
  String get visitD2;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeD.
  ///
  /// In en, this message translates to:
  /// **'Match device follows your phone\'s light or dark setting'**
  String get themeD;

  /// No description provided for @th_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get th_light;

  /// No description provided for @th_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get th_dark;

  /// No description provided for @th_system.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get th_system;

  /// No description provided for @autoSpeak.
  ///
  /// In en, this message translates to:
  /// **'Play sound on flip'**
  String get autoSpeak;

  /// No description provided for @autoSpeakD.
  ///
  /// In en, this message translates to:
  /// **'Hear the word when a card turns over'**
  String get autoSpeakD;

  /// No description provided for @vs_first.
  ///
  /// In en, this message translates to:
  /// **'First time'**
  String get vs_first;

  /// No description provided for @vs_once.
  ///
  /// In en, this message translates to:
  /// **'Once before'**
  String get vs_once;

  /// No description provided for @vs_repeat.
  ///
  /// In en, this message translates to:
  /// **'Twice or more'**
  String get vs_repeat;

  /// No description provided for @visitKnown.
  ///
  /// In en, this message translates to:
  /// **'{n} basic signs marked as known'**
  String visitKnown(int n);

  /// No description provided for @visitSaved.
  ///
  /// In en, this message translates to:
  /// **'Applies from your next round'**
  String get visitSaved;

  /// No description provided for @camPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Read signs with your camera'**
  String get camPermTitle;

  /// 카메라 권한 설명 화면(FR-CAM-01). ML Kit는 기기 안에서 인식한다
  ///
  /// In en, this message translates to:
  /// **'Point your phone at a Korean sign and its text is covered with a translation. Text is read on your phone, and camera images aren\'t saved or uploaded.'**
  String get camPermBody;

  /// No description provided for @camPermDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off'**
  String get camPermDeniedTitle;

  /// No description provided for @camPermDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'To translate signs, Ganpan needs the camera. You can turn it on in your phone\'s Settings → Apps → Ganpan → Permissions. Learning works without it.'**
  String get camPermDeniedBody;

  /// No description provided for @camAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get camAllow;

  /// No description provided for @camOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get camOpenSettings;

  /// No description provided for @camErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the camera'**
  String get camErrorTitle;

  /// No description provided for @camErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Another app may be using it. Learning still works.'**
  String get camErrorBody;

  /// No description provided for @camRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get camRetry;

  /// No description provided for @camAim.
  ///
  /// In en, this message translates to:
  /// **'Point at a sign'**
  String get camAim;

  /// No description provided for @camDlTitle.
  ///
  /// In en, this message translates to:
  /// **'Download translation (≈{mb} MB)'**
  String camDlTitle(int mb);

  /// No description provided for @camDlBody.
  ///
  /// In en, this message translates to:
  /// **'Until then, only signs in our dictionary are translated.'**
  String get camDlBody;

  /// No description provided for @camDlBtn.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get camDlBtn;

  /// No description provided for @camDlBusy.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get camDlBusy;

  /// No description provided for @camDlDone.
  ///
  /// In en, this message translates to:
  /// **'Translation ready'**
  String get camDlDone;

  /// No description provided for @camDlFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download. Check your connection and try again.'**
  String get camDlFailed;

  /// No description provided for @camOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get camOriginal;

  /// No description provided for @readAs.
  ///
  /// In en, this message translates to:
  /// **'Read as'**
  String get readAs;

  /// No description provided for @mtLabel.
  ///
  /// In en, this message translates to:
  /// **'Machine translation'**
  String get mtLabel;

  /// No description provided for @notIn.
  ///
  /// In en, this message translates to:
  /// **'Not in our dictionary yet'**
  String get notIn;

  /// No description provided for @unknownDesc.
  ///
  /// In en, this message translates to:
  /// **'We can\'t explain this sign yet. Save it and it will be matched automatically when a dictionary update includes it.'**
  String get unknownDesc;

  /// No description provided for @saveLater.
  ///
  /// In en, this message translates to:
  /// **'Save for later'**
  String get saveLater;

  /// No description provided for @saveLaterSoon.
  ///
  /// In en, this message translates to:
  /// **'Saving arrives in the next update'**
  String get saveLaterSoon;

  /// No description provided for @similar.
  ///
  /// In en, this message translates to:
  /// **'Similar signs'**
  String get similar;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @camIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera paused to save battery'**
  String get camIdleTitle;

  /// No description provided for @camIdleTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to resume'**
  String get camIdleTap;

  /// No description provided for @camFlash.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get camFlash;

  /// No description provided for @camPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get camPause;

  /// No description provided for @camResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get camResume;

  /// No description provided for @addToDeck.
  ///
  /// In en, this message translates to:
  /// **'+ Add to deck'**
  String get addToDeck;

  /// No description provided for @inDeckAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'In deck ✓ · Add photo'**
  String get inDeckAddPhoto;

  /// No description provided for @addedToStreet.
  ///
  /// In en, this message translates to:
  /// **'Added to My Street'**
  String get addedToStreet;

  /// No description provided for @photoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get photoAdded;

  /// No description provided for @alreadyInDeck.
  ///
  /// In en, this message translates to:
  /// **'Already in your deck'**
  String get alreadyInDeck;

  /// No description provided for @savedForLater.
  ///
  /// In en, this message translates to:
  /// **'Saved. Find it in Deck → Unknown.'**
  String get savedForLater;

  /// No description provided for @alreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Already saved'**
  String get alreadySaved;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get saveFailed;

  /// No description provided for @deckDecks.
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get deckDecks;

  /// No description provided for @deckFavs.
  ///
  /// In en, this message translates to:
  /// **'★ Favorites'**
  String get deckFavs;

  /// No description provided for @deckStreet.
  ///
  /// In en, this message translates to:
  /// **'My Street'**
  String get deckStreet;

  /// No description provided for @deckUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get deckUnknown;

  /// No description provided for @deckAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get deckAll;

  /// No description provided for @noFav.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the star on a card.'**
  String get noFav;

  /// No description provided for @noStreet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Add signs from the camera.'**
  String get noStreet;

  /// No description provided for @noUnknown.
  ///
  /// In en, this message translates to:
  /// **'Signs we couldn\'t explain will show up here.'**
  String get noUnknown;

  /// No description provided for @removeDeck.
  ///
  /// In en, this message translates to:
  /// **'Remove from deck'**
  String get removeDeck;

  /// No description provided for @restoreDeck.
  ///
  /// In en, this message translates to:
  /// **'Put back in deck'**
  String get restoreDeck;

  /// No description provided for @removedDeck.
  ///
  /// In en, this message translates to:
  /// **'Removed from deck'**
  String get removedDeck;

  /// No description provided for @restoredDeck.
  ///
  /// In en, this message translates to:
  /// **'Back in deck'**
  String get restoredDeck;

  /// No description provided for @dueNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get dueNew;

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueNow;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'in {n}d'**
  String dueInDays(int n);

  /// No description provided for @studyThisDeck.
  ///
  /// In en, this message translates to:
  /// **'Study this deck'**
  String get studyThisDeck;

  /// No description provided for @nowInDictionary.
  ///
  /// In en, this message translates to:
  /// **'Now in our dictionary'**
  String get nowInDictionary;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteItem;

  /// No description provided for @deletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get deletePhoto;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @yourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get yourPhoto;

  /// No description provided for @outOfDeck.
  ///
  /// In en, this message translates to:
  /// **'Not in deck'**
  String get outOfDeck;

  /// No description provided for @camQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get camQuiz;

  /// No description provided for @quizHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a ? to guess what the sign means'**
  String get quizHint;

  /// No description provided for @quizQ.
  ///
  /// In en, this message translates to:
  /// **'What does this sign mean?'**
  String get quizQ;

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get quizCorrect;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get quizWrong;

  /// No description provided for @studyFirst.
  ///
  /// In en, this message translates to:
  /// **'+ Add and study it first'**
  String get studyFirst;

  /// No description provided for @quizUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not enough signs for a quiz yet'**
  String get quizUnavailable;

  /// No description provided for @aboutPanel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutPanel;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Photo credits'**
  String get credits;

  /// No description provided for @creditsD.
  ///
  /// In en, this message translates to:
  /// **'Who took the sign photos and under which license'**
  String get creditsD;

  /// No description provided for @ossLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get ossLicenses;

  /// No description provided for @ossLicensesD.
  ///
  /// In en, this message translates to:
  /// **'Fonts and libraries used in this app'**
  String get ossLicensesD;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @creditsIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign photos are shared under Creative Commons or public domain licenses. Thank you to every photographer.'**
  String get creditsIntro;

  /// No description provided for @photoInfo.
  ///
  /// In en, this message translates to:
  /// **'About this photo'**
  String get photoInfo;

  /// No description provided for @usedFor.
  ///
  /// In en, this message translates to:
  /// **'Used for: {words}'**
  String usedFor(String words);

  /// No description provided for @ob1Title.
  ///
  /// In en, this message translates to:
  /// **'Learn Korean from street signs'**
  String get ob1Title;

  /// No description provided for @ob1Body.
  ///
  /// In en, this message translates to:
  /// **'For travelers who can read Hangul. Every card is a real sign you\'ll see in Korea.'**
  String get ob1Body;

  /// No description provided for @obLang.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get obLang;

  /// No description provided for @ob2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip, swipe to sort'**
  String get ob2Title;

  /// No description provided for @ob2Body.
  ///
  /// In en, this message translates to:
  /// **'Swipe right if you knew it. Swipe left and it comes back in a few cards.'**
  String get ob2Body;

  /// No description provided for @ob2Flip.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip'**
  String get ob2Flip;

  /// No description provided for @ob2Got.
  ///
  /// In en, this message translates to:
  /// **'Got it →'**
  String get ob2Got;

  /// No description provided for @ob2Again.
  ///
  /// In en, this message translates to:
  /// **'← Again'**
  String get ob2Again;

  /// No description provided for @ob3Title.
  ///
  /// In en, this message translates to:
  /// **'10 cards = one flight'**
  String get ob3Title;

  /// No description provided for @ob3Body.
  ///
  /// In en, this message translates to:
  /// **'Finish a round to fly to the next stop on your Korea trip.'**
  String get ob3Body;

  /// No description provided for @ob4Title.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at a sign'**
  String get ob4Title;

  /// No description provided for @ob4Body.
  ///
  /// In en, this message translates to:
  /// **'Translations appear right on top of the sign. We\'ll ask for camera access the first time you open the camera.'**
  String get ob4Body;

  /// No description provided for @ob4Plate.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get ob4Plate;

  /// No description provided for @obQ.
  ///
  /// In en, this message translates to:
  /// **'How many times have you been to Korea?'**
  String get obQ;

  /// No description provided for @obQBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll use this to pick which signs come first. You can change it in Settings.'**
  String get obQBody;

  /// No description provided for @obStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get obStart;

  /// No description provided for @obSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get obSkip;

  /// No description provided for @obNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get obNext;

  /// No description provided for @obDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get obDone;

  /// No description provided for @obPage.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String obPage(int n, int total);

  /// No description provided for @introAgain.
  ///
  /// In en, this message translates to:
  /// **'Show intro again'**
  String get introAgain;

  /// No description provided for @introAgainD.
  ///
  /// In en, this message translates to:
  /// **'The 4 cards you saw on first launch'**
  String get introAgainD;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageD.
  ///
  /// In en, this message translates to:
  /// **'App text and translation language'**
  String get languageD;

  /// No description provided for @lang_system.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get lang_system;

  /// No description provided for @dataSaver.
  ///
  /// In en, this message translates to:
  /// **'Data saver'**
  String get dataSaver;

  /// No description provided for @dataSaverD.
  ///
  /// In en, this message translates to:
  /// **'On mobile data, new photos and audio download only on Wi-Fi'**
  String get dataSaverD;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupD.
  ///
  /// In en, this message translates to:
  /// **'{n} photos backed up · {m} kept on this phone only. Your progress is backed up with Android backup.'**
  String backupD(int n, int m);

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy;

  /// No description provided for @privacyD.
  ///
  /// In en, this message translates to:
  /// **'What the app keeps on your phone and what it sends'**
  String get privacyD;

  /// No description provided for @dataPanel.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataPanel;

  /// No description provided for @stable.
  ///
  /// In en, this message translates to:
  /// **'Stable time'**
  String get stable;

  /// No description provided for @stableD.
  ///
  /// In en, this message translates to:
  /// **'How long text must stay still before it is translated'**
  String get stableD;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Translation model'**
  String get model;

  /// No description provided for @modelReady.
  ///
  /// In en, this message translates to:
  /// **'Downloaded (≈{mb} MB)'**
  String modelReady(int mb);

  /// No description provided for @modelMissing.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded. Signs in our dictionary still work.'**
  String get modelMissing;

  /// No description provided for @modelBusy.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get modelBusy;

  /// No description provided for @modelDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get modelDownload;

  /// No description provided for @modelDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get modelDelete;

  /// No description provided for @modelDeleted.
  ///
  /// In en, this message translates to:
  /// **'Translation model deleted'**
  String get modelDeleted;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get stats;

  /// No description provided for @statsD.
  ///
  /// In en, this message translates to:
  /// **'Copy your study numbers (stays on this phone until you paste it)'**
  String get statsD;

  /// No description provided for @statsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get statsCopy;

  /// No description provided for @statsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied as JSON'**
  String get statsCopied;

  /// No description provided for @drawnNote.
  ///
  /// In en, this message translates to:
  /// **'Drawn sign · real photo coming soon'**
  String get drawnNote;

  /// No description provided for @aiNote.
  ///
  /// In en, this message translates to:
  /// **'AI-generated image · real photo coming soon'**
  String get aiNote;

  /// No description provided for @editedNote.
  ///
  /// In en, this message translates to:
  /// **'sign text edited for learning'**
  String get editedNote;

  /// No description provided for @scopeEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {scope} yet · Study all cards'**
  String scopeEmptyCta(String scope);

  /// No description provided for @scopeEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No cards to study here right now.'**
  String get scopeEmptyHint;

  /// No description provided for @deckNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing to study in this deck right now.'**
  String get deckNothingDue;

  /// No description provided for @photoCredit.
  ///
  /// In en, this message translates to:
  /// **'Photo by {author} · {license}'**
  String photoCredit(String author, String license);

  /// No description provided for @photoLine.
  ///
  /// In en, this message translates to:
  /// **'Photo: {credit}'**
  String photoLine(String credit);

  /// No description provided for @publicDomain.
  ///
  /// In en, this message translates to:
  /// **'Public domain'**
  String get publicDomain;

  /// No description provided for @modelPairEn.
  ///
  /// In en, this message translates to:
  /// **'Korean → English'**
  String get modelPairEn;

  /// No description provided for @modelPairZh.
  ///
  /// In en, this message translates to:
  /// **'Korean → Chinese'**
  String get modelPairZh;

  /// No description provided for @actFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get actFlip;

  /// No description provided for @savedDone.
  ///
  /// In en, this message translates to:
  /// **'Saved ✓'**
  String get savedDone;

  /// No description provided for @brandTag.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brandTag;

  /// No description provided for @brandSuffix.
  ///
  /// In en, this message translates to:
  /// **'brand'**
  String get brandSuffix;

  /// No description provided for @obBrand.
  ///
  /// In en, this message translates to:
  /// **'Chain names like GS25 or 한솥 are brands. Their cards tell you what kind of place it is and carry this tag.'**
  String get obBrand;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
