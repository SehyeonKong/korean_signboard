// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ganpan';

  @override
  String get tabLearn => 'Learn';

  @override
  String get tabCamera => 'Camera';

  @override
  String get tabDeck => 'Deck';

  @override
  String get tabSettings => 'Settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get qPlace => 'What kind of place is this?';

  @override
  String get qSign => 'What does this sign mean?';

  @override
  String get tapFlip => 'Tap the card to flip';

  @override
  String get spotted => 'Spotted on your trip —';

  @override
  String get howSay => 'How to say it';

  @override
  String said(String kw, String pr) {
    return 'Written $kw, said [$pr]';
  }

  @override
  String get againBtn => 'Again';

  @override
  String get gotBtn => 'Got it';

  @override
  String get round => 'Round';

  @override
  String toDest(String x) {
    return 'To $x';
  }

  @override
  String get say => 'Say it here';

  @override
  String get photo => 'Photo';

  @override
  String get stampGot => 'GOT IT';

  @override
  String get stampAgain => 'AGAIN';

  @override
  String get stampNext => 'NEXT';

  @override
  String get deviceVoice => 'Device voice for now (studio voice coming soon)';

  @override
  String get allCaught => 'All caught up for now';

  @override
  String get routeMap => 'Route map';

  @override
  String get filter => 'Cards';

  @override
  String get doneTitle => 'Nice work';

  @override
  String get nextFlight => 'Next flight';

  @override
  String get retry3 => 'Retry for ★★★';

  @override
  String get flyAgain => 'Fly again';

  @override
  String get arrived => 'Arrived';

  @override
  String stopNo(String n) {
    return 'Stop $n';
  }

  @override
  String nextStop(String n) {
    return 'Next stop · $n';
  }

  @override
  String get cleared => 'Cleared';

  @override
  String flyTo(String x) {
    return 'Fly to $x';
  }

  @override
  String continueTo(String x) {
    return 'Back to $x';
  }

  @override
  String roundSigns(String n, int k) {
    return 'Round $n · $k signs';
  }

  @override
  String get scopeAll => 'All cards';

  @override
  String get scopeFavs => 'Favorites';

  @override
  String get scopeStreet => 'My Street';

  @override
  String get scopeEssentials => 'Travel essentials';

  @override
  String get byCategory => 'By category';

  @override
  String get apply => 'Apply';

  @override
  String get myRoute => 'My route';

  @override
  String tripKick(int n) {
    return 'Korea trip · $n stops';
  }

  @override
  String get nextTag => 'Next flight';

  @override
  String get arrivedTag => 'Arrived';

  @override
  String get firstTry => 'right first try';

  @override
  String get visa => 'Visa';

  @override
  String get undo => 'Undo';

  @override
  String get favorite => 'Favorite';

  @override
  String get playPronunciation => 'Play pronunciation';

  @override
  String get playSentence => 'Play sentence';

  @override
  String get deviceVoiceShort => 'Device voice';

  @override
  String get noKoreanVoice =>
      'No Korean voice on this device. Add one in Android Settings → Text-to-speech.';

  @override
  String get tripComplete => 'Trip complete';

  @override
  String tripDoneD(int n, int s) {
    return 'All $n stops · ★ $s';
  }

  @override
  String get freeTravel => 'Free travel';

  @override
  String get chooseNext => 'Choose your next stop';

  @override
  String get freeHint => 'Tap any stop on the map to fly there.';

  @override
  String get chooseStop => 'Choose any stop';

  @override
  String get finishFirst => 'Finish this round first';

  @override
  String get newBadge => 'NEW';

  @override
  String newStops(int n) {
    return '$n new stops added';
  }

  @override
  String get stopShort => 'STOP';

  @override
  String get lang => 'Language';

  @override
  String get visitQ2 => 'Trips to Korea';

  @override
  String get visitD2 => 'Decides which signs come first';

  @override
  String get theme => 'Theme';

  @override
  String get themeD =>
      'Match device follows your phone\'s light or dark setting';

  @override
  String get th_light => 'Light';

  @override
  String get th_dark => 'Dark';

  @override
  String get th_system => 'Match device';

  @override
  String get autoSpeak => 'Play sound on flip';

  @override
  String get autoSpeakD => 'Hear the word when a card turns over';

  @override
  String get vs_first => 'First time';

  @override
  String get vs_once => 'Once before';

  @override
  String get vs_repeat => 'Twice or more';

  @override
  String visitKnown(int n) {
    return '$n basic signs marked as known';
  }

  @override
  String get visitSaved => 'Applies from your next round';

  @override
  String get camPermTitle => 'Read signs with your camera';

  @override
  String get camPermBody =>
      'Point your phone at a Korean sign and its text is covered with a translation. Text is read on your phone, and camera images aren\'t saved or uploaded.';

  @override
  String get camPermDeniedTitle => 'Camera access is off';

  @override
  String get camPermDeniedBody =>
      'To translate signs, Ganpan needs the camera. You can turn it on in your phone\'s Settings → Apps → Ganpan → Permissions. Learning works without it.';

  @override
  String get camAllow => 'Allow camera';

  @override
  String get camOpenSettings => 'Open settings';

  @override
  String get camErrorTitle => 'Couldn\'t start the camera';

  @override
  String get camErrorBody =>
      'Another app may be using it. Learning still works.';

  @override
  String get camRetry => 'Retry';

  @override
  String get camAim => 'Point at a sign';

  @override
  String camDlTitle(int mb) {
    return 'Download translation (≈$mb MB)';
  }

  @override
  String get camDlBody =>
      'Until then, only signs in our dictionary are translated.';

  @override
  String get camDlBtn => 'Download';

  @override
  String get camDlBusy => 'Downloading…';

  @override
  String get camDlDone => 'Translation ready';

  @override
  String get camDlFailed =>
      'Couldn\'t download. Check your connection and try again.';

  @override
  String get camOriginal => 'Original';

  @override
  String get readAs => 'Read as';

  @override
  String get mtLabel => 'Machine translation';

  @override
  String get notIn => 'Not in our dictionary yet';

  @override
  String get unknownDesc =>
      'We can\'t explain this sign yet. Save it and it will be matched automatically when a dictionary update includes it.';

  @override
  String get saveLater => 'Save for later';

  @override
  String get saveLaterSoon => 'Saving arrives in the next update';

  @override
  String get similar => 'Similar signs';

  @override
  String get back => 'Back';

  @override
  String get camIdleTitle => 'Camera paused to save battery';

  @override
  String get camIdleTap => 'Tap to resume';

  @override
  String get camFlash => 'Flash';

  @override
  String get camPause => 'Pause';

  @override
  String get camResume => 'Resume';

  @override
  String get addToDeck => '+ Add to deck';

  @override
  String get inDeckAddPhoto => 'In deck ✓ · Add photo';

  @override
  String get addedToStreet => 'Added to My Street';

  @override
  String get photoAdded => 'Photo added';

  @override
  String get alreadyInDeck => 'Already in your deck';

  @override
  String get savedForLater => 'Saved. Find it in Deck → Unknown.';

  @override
  String get alreadySaved => 'Already saved';

  @override
  String get saveFailed => 'Couldn\'t save. Try again.';

  @override
  String get deckDecks => 'Decks';

  @override
  String get deckFavs => '★ Favorites';

  @override
  String get deckStreet => 'My Street';

  @override
  String get deckUnknown => 'Unknown';

  @override
  String get deckAll => 'All';

  @override
  String get noFav => 'No favorites yet. Tap the star on a card.';

  @override
  String get noStreet => 'Nothing here yet. Add signs from the camera.';

  @override
  String get noUnknown => 'Signs we couldn\'t explain will show up here.';

  @override
  String get removeDeck => 'Remove from deck';

  @override
  String get restoreDeck => 'Put back in deck';

  @override
  String get removedDeck => 'Removed from deck';

  @override
  String get restoredDeck => 'Back in deck';

  @override
  String get dueNew => 'New';

  @override
  String get dueNow => 'Due';

  @override
  String dueInDays(int n) {
    return 'in ${n}d';
  }

  @override
  String get studyThisDeck => 'Study this deck';

  @override
  String get nowInDictionary => 'Now in our dictionary';

  @override
  String get deleteItem => 'Delete';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get deleted => 'Deleted';

  @override
  String get yourPhoto => 'Your photo';

  @override
  String get outOfDeck => 'Not in deck';

  @override
  String get camQuiz => 'Quiz';

  @override
  String get quizHint => 'Tap a ? to guess what the sign means';

  @override
  String get quizQ => 'What does this sign mean?';

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizWrong => 'Not quite.';

  @override
  String get studyFirst => '+ Add and study it first';

  @override
  String get quizUnavailable => 'Not enough signs for a quiz yet';

  @override
  String get aboutPanel => 'About';

  @override
  String get credits => 'Photo credits';

  @override
  String get creditsD => 'Who took the sign photos and under which license';

  @override
  String get ossLicenses => 'Open-source licenses';

  @override
  String get ossLicensesD => 'Fonts and libraries used in this app';

  @override
  String get show => 'Show';

  @override
  String get creditsIntro =>
      'Sign photos are shared under Creative Commons or public domain licenses. Thank you to every photographer.';

  @override
  String get photoInfo => 'About this photo';

  @override
  String usedFor(String words) {
    return 'Used for: $words';
  }

  @override
  String get ob1Title => 'Learn Korean from street signs';

  @override
  String get ob1Body =>
      'For travelers who can read Hangul. Every card is a real sign you\'ll see in Korea.';

  @override
  String get obLang => 'App language';

  @override
  String get ob2Title => 'Tap to flip, swipe to sort';

  @override
  String get ob2Body =>
      'Swipe right if you knew it. Swipe left and it comes back in a few cards.';

  @override
  String get ob2Flip => 'Tap to flip';

  @override
  String get ob2Got => 'Got it →';

  @override
  String get ob2Again => '← Again';

  @override
  String get ob3Title => '10 cards = one flight';

  @override
  String get ob3Body =>
      'Finish a round to fly to the next stop on your Korea trip.';

  @override
  String get ob4Title => 'Point your camera at a sign';

  @override
  String get ob4Body =>
      'Translations appear right on top of the sign. We\'ll ask for camera access the first time you open the camera.';

  @override
  String get ob4Plate => 'Pharmacy';

  @override
  String get obQ => 'How many times have you been to Korea?';

  @override
  String get obQBody =>
      'We\'ll use this to pick which signs come first. You can change it in Settings.';

  @override
  String get obStart => 'Start';

  @override
  String get obSkip => 'Skip';

  @override
  String get obNext => 'Next';

  @override
  String get obDone => 'Done';

  @override
  String obPage(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String get introAgain => 'Show intro again';

  @override
  String get introAgainD => 'The 4 cards you saw on first launch';

  @override
  String get language => 'Language';

  @override
  String get languageD => 'App text and translation language';

  @override
  String get lang_system => 'Match device';

  @override
  String get dataSaver => 'Data saver';

  @override
  String get dataSaverD =>
      'On mobile data, new photos and audio download only on Wi-Fi';

  @override
  String get backup => 'Backup';

  @override
  String backupD(int n, int m) {
    return '$n photos backed up · $m kept on this phone only. Your progress is backed up with Android backup.';
  }

  @override
  String get privacy => 'Privacy policy';

  @override
  String get privacyD => 'What the app keeps on your phone and what it sends';

  @override
  String get dataPanel => 'Data';

  @override
  String get stable => 'Stable time';

  @override
  String get stableD => 'How long text must stay still before it is translated';

  @override
  String get model => 'Translation model';

  @override
  String modelReady(int mb) {
    return 'Downloaded (≈$mb MB)';
  }

  @override
  String get modelMissing =>
      'Not downloaded. Signs in our dictionary still work.';

  @override
  String get modelBusy => 'Downloading…';

  @override
  String get modelDownload => 'Download';

  @override
  String get modelDelete => 'Delete';

  @override
  String get modelDeleted => 'Translation model deleted';

  @override
  String get stats => 'Statistics';

  @override
  String get statsD =>
      'Copy your study numbers (stays on this phone until you paste it)';

  @override
  String get statsCopy => 'Copy';

  @override
  String get statsCopied => 'Copied as JSON';

  @override
  String get drawnNote => 'Drawn sign · real photo coming soon';

  @override
  String get aiNote => 'AI-generated image · real photo coming soon';

  @override
  String get editedNote => 'sign text edited for learning';

  @override
  String scopeEmptyCta(String scope) {
    return 'Nothing in $scope yet · Study all cards';
  }

  @override
  String get scopeEmptyHint => 'No cards to study here right now.';

  @override
  String get deckNothingDue => 'Nothing to study in this deck right now.';

  @override
  String photoCredit(String author, String license) {
    return 'Photo by $author · $license';
  }

  @override
  String photoLine(String credit) {
    return 'Photo: $credit';
  }

  @override
  String get publicDomain => 'Public domain';

  @override
  String get modelPairEn => 'Korean → English';

  @override
  String get modelPairZh => 'Korean → Chinese';

  @override
  String get actFlip => 'Flip';

  @override
  String get savedDone => 'Saved ✓';

  @override
  String get brandTag => 'Brand';

  @override
  String get brandSuffix => 'brand';

  @override
  String get obBrand =>
      'Chain names like GS25 or 한솥 are brands. Their cards tell you what kind of place it is and carry this tag.';
}
