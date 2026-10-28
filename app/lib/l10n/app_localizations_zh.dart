// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Ganpan';

  @override
  String get tabLearn => '学习';

  @override
  String get tabCamera => '相机';

  @override
  String get tabDeck => '卡组';

  @override
  String get tabSettings => '设置';

  @override
  String get comingSoon => '即将推出';

  @override
  String get qPlace => '这是什么地方？';

  @override
  String get qSign => '这个标志是什么意思？';

  @override
  String get tapFlip => '点击卡片翻面';

  @override
  String get spotted => '旅途中看到的 —';

  @override
  String get howSay => '怎么读';

  @override
  String said(String kw, String pr) {
    return '写作$kw，读作[$pr]';
  }

  @override
  String get againBtn => '再来';

  @override
  String get gotBtn => '记住了';

  @override
  String get round => '轮次';

  @override
  String toDest(String x) {
    return '飞往 $x';
  }

  @override
  String get say => '在这里这样说';

  @override
  String get photo => '照片';

  @override
  String get stampGot => '记住了';

  @override
  String get stampAgain => '再来';

  @override
  String get stampNext => '下一张';

  @override
  String get deviceVoice => '暂用设备语音（专业配音即将上线）';

  @override
  String get allCaught => '暂时没有新卡片';

  @override
  String get routeMap => '路线图';

  @override
  String get filter => '卡片';

  @override
  String get doneTitle => '做得好';

  @override
  String get nextFlight => '下一班航班';

  @override
  String get retry3 => '再飞一次拿★★★';

  @override
  String get flyAgain => '再飞一次';

  @override
  String get arrived => '已抵达';

  @override
  String stopNo(String n) {
    return '第$n站';
  }

  @override
  String nextStop(String n) {
    return '下一站 · $n';
  }

  @override
  String get cleared => '已完成';

  @override
  String flyTo(String x) {
    return '飞往$x';
  }

  @override
  String continueTo(String x) {
    return '返回$x';
  }

  @override
  String roundSigns(String n, int k) {
    return '第$n轮 · $k个招牌';
  }

  @override
  String get scopeAll => '全部';

  @override
  String get scopeFavs => '收藏';

  @override
  String get scopeStreet => '街头卡片';

  @override
  String get scopeEssentials => '旅行必备';

  @override
  String get byCategory => '按类别';

  @override
  String get apply => '应用';

  @override
  String get myRoute => '我的路线';

  @override
  String tripKick(int n) {
    return '韩国之旅 · $n站';
  }

  @override
  String get nextTag => '下一班';

  @override
  String get arrivedTag => '已抵达';

  @override
  String get firstTry => '一次答对';

  @override
  String get visa => '签证';

  @override
  String get undo => '撤销';

  @override
  String get favorite => '收藏';

  @override
  String get playPronunciation => '播放读音';

  @override
  String get playSentence => '播放句子';

  @override
  String get deviceVoiceShort => '设备语音';

  @override
  String get noKoreanVoice => '此设备没有韩语语音。请在 Android 设置 → 文字转语音 中添加。';

  @override
  String get tripComplete => '旅程完成';

  @override
  String tripDoneD(int n, int s) {
    return '全部$n站 · ★ $s';
  }

  @override
  String get freeTravel => '自由旅行';

  @override
  String get chooseNext => '选择下一站';

  @override
  String get freeHint => '点地图上的任意一站就能飞过去。';

  @override
  String get chooseStop => '选择任意一站';

  @override
  String get finishFirst => '请先完成这一轮';

  @override
  String get newBadge => '新';

  @override
  String newStops(int n) {
    return '新增$n站';
  }

  @override
  String get stopShort => 'STOP';

  @override
  String get lang => '语言';

  @override
  String get visitQ2 => '来韩国的次数';

  @override
  String get visitD2 => '决定先学哪些招牌';

  @override
  String get theme => '主题';

  @override
  String get themeD => '“跟随系统”会随手机的浅色/深色设置变化';

  @override
  String get th_light => '浅色';

  @override
  String get th_dark => '深色';

  @override
  String get th_system => '跟随系统';

  @override
  String get autoSpeak => '翻面时发音';

  @override
  String get autoSpeakD => '卡片翻过来时朗读韩语';

  @override
  String get vs_first => '第一次';

  @override
  String get vs_once => '来过一次';

  @override
  String get vs_repeat => '两次以上';

  @override
  String visitKnown(int n) {
    return '已把$n个基础标志标为认识';
  }

  @override
  String get visitSaved => '从下一轮开始生效';

  @override
  String get camPermTitle => '用相机读招牌';

  @override
  String get camPermBody => '把手机对准韩文招牌，文字上会显示译文。文字在手机上识别，相机画面不会保存或上传。';

  @override
  String get camPermDeniedTitle => '相机权限已关闭';

  @override
  String get camPermDeniedBody =>
      '翻译招牌需要使用相机。可以在手机的 设置 → 应用 → Ganpan → 权限 中打开。不用相机也能继续学习。';

  @override
  String get camAllow => '允许使用相机';

  @override
  String get camOpenSettings => '打开设置';

  @override
  String get camErrorTitle => '无法启动相机';

  @override
  String get camErrorBody => '可能有其他应用正在使用相机。学习功能仍可使用。';

  @override
  String get camRetry => '重试';

  @override
  String get camAim => '对准招牌';

  @override
  String camDlTitle(int mb) {
    return '下载翻译模型（约$mb MB）';
  }

  @override
  String get camDlBody => '下载前只翻译词典里有的招牌。';

  @override
  String get camDlBtn => '下载';

  @override
  String get camDlBusy => '正在下载…';

  @override
  String get camDlDone => '翻译已就绪';

  @override
  String get camDlFailed => '下载失败。请检查网络后重试。';

  @override
  String get camOriginal => '原文';

  @override
  String get readAs => '识别为';

  @override
  String get mtLabel => '机器翻译';

  @override
  String get notIn => '词典里还没有';

  @override
  String get unknownDesc => '暂时无法解释这个招牌。保存后，词典更新收录它时会自动匹配。';

  @override
  String get saveLater => '稍后再看';

  @override
  String get saveLaterSoon => '保存功能将在下次更新中提供';

  @override
  String get similar => '相似招牌';

  @override
  String get back => '返回';

  @override
  String get camIdleTitle => '为省电已暂停相机';

  @override
  String get camIdleTap => '点击继续';

  @override
  String get camFlash => '闪光灯';

  @override
  String get camPause => '暂停';

  @override
  String get camResume => '继续';

  @override
  String get addToDeck => '+ 加入卡组';

  @override
  String get inDeckAddPhoto => '已在卡组 ✓ · 添加照片';

  @override
  String get addedToStreet => '已加入街头卡片';

  @override
  String get photoAdded => '已添加照片';

  @override
  String get alreadyInDeck => '已经在卡组里';

  @override
  String get savedForLater => '已保存。可在 卡组 → 未收录 中查看。';

  @override
  String get alreadySaved => '已经保存过';

  @override
  String get saveFailed => '保存失败，请重试。';

  @override
  String get deckDecks => '分类卡组';

  @override
  String get deckFavs => '★ 收藏';

  @override
  String get deckStreet => '街头卡片';

  @override
  String get deckUnknown => '未收录';

  @override
  String get deckAll => '全部';

  @override
  String get noFav => '还没有收藏。点卡片上的星标。';

  @override
  String get noStreet => '这里还是空的。用相机添加招牌吧。';

  @override
  String get noUnknown => '无法解释的招牌会显示在这里。';

  @override
  String get removeDeck => '移出卡组';

  @override
  String get restoreDeck => '放回卡组';

  @override
  String get removedDeck => '已移出卡组';

  @override
  String get restoredDeck => '已放回卡组';

  @override
  String get dueNew => '新';

  @override
  String get dueNow => '待复习';

  @override
  String dueInDays(int n) {
    return '$n天后';
  }

  @override
  String get studyThisDeck => '学习这个卡组';

  @override
  String get nowInDictionary => '已收录';

  @override
  String get deleteItem => '删除';

  @override
  String get deletePhoto => '删除照片';

  @override
  String get deleted => '已删除';

  @override
  String get yourPhoto => '你的照片';

  @override
  String get outOfDeck => '不在卡组';

  @override
  String get camQuiz => '测验';

  @override
  String get quizHint => '点“?”猜猜招牌的意思';

  @override
  String get quizQ => '这个标志是什么意思？';

  @override
  String get quizCorrect => '答对了！';

  @override
  String get quizWrong => '不太对。';

  @override
  String get studyFirst => '+ 加入并优先学习';

  @override
  String get quizUnavailable => '招牌太少，暂时无法出题';

  @override
  String get aboutPanel => '关于';

  @override
  String get credits => '照片来源';

  @override
  String get creditsD => '招牌照片的作者和许可';

  @override
  String get ossLicenses => '开源许可';

  @override
  String get ossLicensesD => '本应用使用的字体和库';

  @override
  String get show => '查看';

  @override
  String get creditsIntro => '招牌照片按知识共享（CC）或公有领域许可使用。感谢每一位摄影者。';

  @override
  String get photoInfo => '关于这张照片';

  @override
  String usedFor(String words) {
    return '用于：$words';
  }

  @override
  String get ob1Title => '通过街头招牌学韩语';

  @override
  String get ob1Body => '适合会读韩文字母的游客。每张卡片都是你在韩国会看到的真实招牌。';

  @override
  String get obLang => '应用语言';

  @override
  String get ob2Title => '点一下翻面，滑动分类';

  @override
  String get ob2Body => '认识就往右滑。往左滑，过几张后会再出现。';

  @override
  String get ob2Flip => '点一下翻面';

  @override
  String get ob2Got => '记住了 →';

  @override
  String get ob2Again => '← 再来';

  @override
  String get ob3Title => '10张卡 = 一次飞行';

  @override
  String get ob3Body => '完成一轮，就能飞往韩国之旅的下一站。';

  @override
  String get ob4Title => '用相机对准招牌';

  @override
  String get ob4Body => '翻译会直接显示在招牌上。第一次打开相机时会请求相机权限。';

  @override
  String get ob4Plate => '药店';

  @override
  String get obQ => '你来过韩国几次？';

  @override
  String get obQBody => '我们会据此决定先学哪些招牌。之后可以在设置里修改。';

  @override
  String get obStart => '开始';

  @override
  String get obSkip => '跳过';

  @override
  String get obNext => '下一步';

  @override
  String get obDone => '完成';

  @override
  String obPage(int n, int total) {
    return '第$n页，共$total页';
  }

  @override
  String get introAgain => '再看一遍使用说明';

  @override
  String get introAgainD => '首次打开时看到的4张说明';

  @override
  String get language => '语言';

  @override
  String get languageD => '应用文字和翻译语言';

  @override
  String get lang_system => '跟随系统';

  @override
  String get dataSaver => '省流量';

  @override
  String get dataSaverD => '使用移动数据时，新照片和音频只在 Wi-Fi 下下载';

  @override
  String get backup => '备份';

  @override
  String backupD(int n, int m) {
    return '已备份$n张照片 · $m张仅保存在本机。学习进度通过 Android 备份保存。';
  }

  @override
  String get privacy => '隐私政策';

  @override
  String get privacyD => '应用在手机上保存什么、会发送什么';

  @override
  String get dataPanel => '数据';

  @override
  String get stable => '稳定时间';

  @override
  String get stableD => '文字保持多久不动后开始翻译';

  @override
  String get model => '翻译模型';

  @override
  String modelReady(int mb) {
    return '已下载（约$mb MB）';
  }

  @override
  String get modelMissing => '未下载。词典里的招牌仍可使用。';

  @override
  String get modelBusy => '下载中…';

  @override
  String get modelDownload => '下载';

  @override
  String get modelDelete => '删除';

  @override
  String get modelDeleted => '翻译模型已删除';

  @override
  String get stats => '统计';

  @override
  String get statsD => '复制学习数据（粘贴前不会离开本机）';

  @override
  String get statsCopy => '复制';

  @override
  String get statsCopied => '已复制为 JSON';

  @override
  String get drawnNote => '示意图 · 实拍照片即将更新';

  @override
  String get aiNote => 'AI 生成图片 · 实拍照片即将更新';

  @override
  String get editedNote => '招牌文字为学习而修改';

  @override
  String scopeEmptyCta(String scope) {
    return '$scope里暂时没有卡片 · 学习全部卡片';
  }

  @override
  String get scopeEmptyHint => '这里暂时没有可学习的卡片。';

  @override
  String get deckNothingDue => '这个卡组暂时没有要学习的卡片。';

  @override
  String photoCredit(String author, String license) {
    return '照片：$author · $license';
  }

  @override
  String photoLine(String credit) {
    return '照片：$credit';
  }

  @override
  String get publicDomain => '公有领域';

  @override
  String get modelPairEn => '韩语 → 英语';

  @override
  String get modelPairZh => '韩语 → 中文';

  @override
  String get actFlip => '翻面';

  @override
  String get savedDone => '已保存 ✓';

  @override
  String get brandTag => '品牌';

  @override
  String get brandSuffix => '品牌';

  @override
  String get obBrand => 'GS25、한솥这类是品牌名。卡片上写的是这是什么样的店，并带有这个标记。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'Ganpan';

  @override
  String get tabLearn => '学习';

  @override
  String get tabCamera => '相机';

  @override
  String get tabDeck => '卡组';

  @override
  String get tabSettings => '设置';

  @override
  String get comingSoon => '即将推出';

  @override
  String get qPlace => '这是什么地方？';

  @override
  String get qSign => '这个标志是什么意思？';

  @override
  String get tapFlip => '点击卡片翻面';

  @override
  String get spotted => '旅途中看到的 —';

  @override
  String get howSay => '怎么读';

  @override
  String said(String kw, String pr) {
    return '写作$kw，读作[$pr]';
  }

  @override
  String get againBtn => '再来';

  @override
  String get gotBtn => '记住了';

  @override
  String get round => '轮次';

  @override
  String toDest(String x) {
    return '飞往 $x';
  }

  @override
  String get say => '在这里这样说';

  @override
  String get photo => '照片';

  @override
  String get stampGot => '记住了';

  @override
  String get stampAgain => '再来';

  @override
  String get stampNext => '下一张';

  @override
  String get deviceVoice => '暂用设备语音（专业配音即将上线）';

  @override
  String get allCaught => '暂时没有新卡片';

  @override
  String get routeMap => '路线图';

  @override
  String get filter => '卡片';

  @override
  String get doneTitle => '做得好';

  @override
  String get nextFlight => '下一班航班';

  @override
  String get retry3 => '再飞一次拿★★★';

  @override
  String get flyAgain => '再飞一次';

  @override
  String get arrived => '已抵达';

  @override
  String stopNo(String n) {
    return '第$n站';
  }

  @override
  String nextStop(String n) {
    return '下一站 · $n';
  }

  @override
  String get cleared => '已完成';

  @override
  String flyTo(String x) {
    return '飞往$x';
  }

  @override
  String continueTo(String x) {
    return '返回$x';
  }

  @override
  String roundSigns(String n, int k) {
    return '第$n轮 · $k个招牌';
  }

  @override
  String get scopeAll => '全部';

  @override
  String get scopeFavs => '收藏';

  @override
  String get scopeStreet => '街头卡片';

  @override
  String get scopeEssentials => '旅行必备';

  @override
  String get byCategory => '按类别';

  @override
  String get apply => '应用';

  @override
  String get myRoute => '我的路线';

  @override
  String tripKick(int n) {
    return '韩国之旅 · $n站';
  }

  @override
  String get nextTag => '下一班';

  @override
  String get arrivedTag => '已抵达';

  @override
  String get firstTry => '一次答对';

  @override
  String get visa => '签证';

  @override
  String get undo => '撤销';

  @override
  String get favorite => '收藏';

  @override
  String get playPronunciation => '播放读音';

  @override
  String get playSentence => '播放句子';

  @override
  String get deviceVoiceShort => '设备语音';

  @override
  String get noKoreanVoice => '此设备没有韩语语音。请在 Android 设置 → 文字转语音 中添加。';

  @override
  String get tripComplete => '旅程完成';

  @override
  String tripDoneD(int n, int s) {
    return '全部$n站 · ★ $s';
  }

  @override
  String get freeTravel => '自由旅行';

  @override
  String get chooseNext => '选择下一站';

  @override
  String get freeHint => '点地图上的任意一站就能飞过去。';

  @override
  String get chooseStop => '选择任意一站';

  @override
  String get finishFirst => '请先完成这一轮';

  @override
  String get newBadge => '新';

  @override
  String newStops(int n) {
    return '新增$n站';
  }

  @override
  String get stopShort => 'STOP';

  @override
  String get lang => '语言';

  @override
  String get visitQ2 => '来韩国的次数';

  @override
  String get visitD2 => '决定先学哪些招牌';

  @override
  String get theme => '主题';

  @override
  String get themeD => '“跟随系统”会随手机的浅色/深色设置变化';

  @override
  String get th_light => '浅色';

  @override
  String get th_dark => '深色';

  @override
  String get th_system => '跟随系统';

  @override
  String get autoSpeak => '翻面时发音';

  @override
  String get autoSpeakD => '卡片翻过来时朗读韩语';

  @override
  String get vs_first => '第一次';

  @override
  String get vs_once => '来过一次';

  @override
  String get vs_repeat => '两次以上';

  @override
  String visitKnown(int n) {
    return '已把$n个基础标志标为认识';
  }

  @override
  String get visitSaved => '从下一轮开始生效';

  @override
  String get camPermTitle => '用相机读招牌';

  @override
  String get camPermBody => '把手机对准韩文招牌，文字上会显示译文。文字在手机上识别，相机画面不会保存或上传。';

  @override
  String get camPermDeniedTitle => '相机权限已关闭';

  @override
  String get camPermDeniedBody =>
      '翻译招牌需要使用相机。可以在手机的 设置 → 应用 → Ganpan → 权限 中打开。不用相机也能继续学习。';

  @override
  String get camAllow => '允许使用相机';

  @override
  String get camOpenSettings => '打开设置';

  @override
  String get camErrorTitle => '无法启动相机';

  @override
  String get camErrorBody => '可能有其他应用正在使用相机。学习功能仍可使用。';

  @override
  String get camRetry => '重试';

  @override
  String get camAim => '对准招牌';

  @override
  String camDlTitle(int mb) {
    return '下载翻译模型（约$mb MB）';
  }

  @override
  String get camDlBody => '下载前只翻译词典里有的招牌。';

  @override
  String get camDlBtn => '下载';

  @override
  String get camDlBusy => '正在下载…';

  @override
  String get camDlDone => '翻译已就绪';

  @override
  String get camDlFailed => '下载失败。请检查网络后重试。';

  @override
  String get camOriginal => '原文';

  @override
  String get readAs => '识别为';

  @override
  String get mtLabel => '机器翻译';

  @override
  String get notIn => '词典里还没有';

  @override
  String get unknownDesc => '暂时无法解释这个招牌。保存后，词典更新收录它时会自动匹配。';

  @override
  String get saveLater => '稍后再看';

  @override
  String get saveLaterSoon => '保存功能将在下次更新中提供';

  @override
  String get similar => '相似招牌';

  @override
  String get back => '返回';

  @override
  String get camIdleTitle => '为省电已暂停相机';

  @override
  String get camIdleTap => '点击继续';

  @override
  String get camFlash => '闪光灯';

  @override
  String get camPause => '暂停';

  @override
  String get camResume => '继续';

  @override
  String get addToDeck => '+ 加入卡组';

  @override
  String get inDeckAddPhoto => '已在卡组 ✓ · 添加照片';

  @override
  String get addedToStreet => '已加入街头卡片';

  @override
  String get photoAdded => '已添加照片';

  @override
  String get alreadyInDeck => '已经在卡组里';

  @override
  String get savedForLater => '已保存。可在 卡组 → 未收录 中查看。';

  @override
  String get alreadySaved => '已经保存过';

  @override
  String get saveFailed => '保存失败，请重试。';

  @override
  String get deckDecks => '分类卡组';

  @override
  String get deckFavs => '★ 收藏';

  @override
  String get deckStreet => '街头卡片';

  @override
  String get deckUnknown => '未收录';

  @override
  String get deckAll => '全部';

  @override
  String get noFav => '还没有收藏。点卡片上的星标。';

  @override
  String get noStreet => '这里还是空的。用相机添加招牌吧。';

  @override
  String get noUnknown => '无法解释的招牌会显示在这里。';

  @override
  String get removeDeck => '移出卡组';

  @override
  String get restoreDeck => '放回卡组';

  @override
  String get removedDeck => '已移出卡组';

  @override
  String get restoredDeck => '已放回卡组';

  @override
  String get dueNew => '新';

  @override
  String get dueNow => '待复习';

  @override
  String dueInDays(int n) {
    return '$n天后';
  }

  @override
  String get studyThisDeck => '学习这个卡组';

  @override
  String get nowInDictionary => '已收录';

  @override
  String get deleteItem => '删除';

  @override
  String get deletePhoto => '删除照片';

  @override
  String get deleted => '已删除';

  @override
  String get yourPhoto => '你的照片';

  @override
  String get outOfDeck => '不在卡组';

  @override
  String get camQuiz => '测验';

  @override
  String get quizHint => '点“?”猜猜招牌的意思';

  @override
  String get quizQ => '这个标志是什么意思？';

  @override
  String get quizCorrect => '答对了！';

  @override
  String get quizWrong => '不太对。';

  @override
  String get studyFirst => '+ 加入并优先学习';

  @override
  String get quizUnavailable => '招牌太少，暂时无法出题';

  @override
  String get aboutPanel => '关于';

  @override
  String get credits => '照片来源';

  @override
  String get creditsD => '招牌照片的作者和许可';

  @override
  String get ossLicenses => '开源许可';

  @override
  String get ossLicensesD => '本应用使用的字体和库';

  @override
  String get show => '查看';

  @override
  String get creditsIntro => '招牌照片按知识共享（CC）或公有领域许可使用。感谢每一位摄影者。';

  @override
  String get photoInfo => '关于这张照片';

  @override
  String usedFor(String words) {
    return '用于：$words';
  }

  @override
  String get ob1Title => '通过街头招牌学韩语';

  @override
  String get ob1Body => '适合会读韩文字母的游客。每张卡片都是你在韩国会看到的真实招牌。';

  @override
  String get obLang => '应用语言';

  @override
  String get ob2Title => '点一下翻面，滑动分类';

  @override
  String get ob2Body => '认识就往右滑。往左滑，过几张后会再出现。';

  @override
  String get ob2Flip => '点一下翻面';

  @override
  String get ob2Got => '记住了 →';

  @override
  String get ob2Again => '← 再来';

  @override
  String get ob3Title => '10张卡 = 一次飞行';

  @override
  String get ob3Body => '完成一轮，就能飞往韩国之旅的下一站。';

  @override
  String get ob4Title => '用相机对准招牌';

  @override
  String get ob4Body => '翻译会直接显示在招牌上。第一次打开相机时会请求相机权限。';

  @override
  String get ob4Plate => '药店';

  @override
  String get obQ => '你来过韩国几次？';

  @override
  String get obQBody => '我们会据此决定先学哪些招牌。之后可以在设置里修改。';

  @override
  String get obStart => '开始';

  @override
  String get obSkip => '跳过';

  @override
  String get obNext => '下一步';

  @override
  String get obDone => '完成';

  @override
  String obPage(int n, int total) {
    return '第$n页，共$total页';
  }

  @override
  String get introAgain => '再看一遍使用说明';

  @override
  String get introAgainD => '首次打开时看到的4张说明';

  @override
  String get language => '语言';

  @override
  String get languageD => '应用文字和翻译语言';

  @override
  String get lang_system => '跟随系统';

  @override
  String get dataSaver => '省流量';

  @override
  String get dataSaverD => '使用移动数据时，新照片和音频只在 Wi-Fi 下下载';

  @override
  String get backup => '备份';

  @override
  String backupD(int n, int m) {
    return '已备份$n张照片 · $m张仅保存在本机。学习进度通过 Android 备份保存。';
  }

  @override
  String get privacy => '隐私政策';

  @override
  String get privacyD => '应用在手机上保存什么、会发送什么';

  @override
  String get dataPanel => '数据';

  @override
  String get stable => '稳定时间';

  @override
  String get stableD => '文字保持多久不动后开始翻译';

  @override
  String get model => '翻译模型';

  @override
  String modelReady(int mb) {
    return '已下载（约$mb MB）';
  }

  @override
  String get modelMissing => '未下载。词典里的招牌仍可使用。';

  @override
  String get modelBusy => '下载中…';

  @override
  String get modelDownload => '下载';

  @override
  String get modelDelete => '删除';

  @override
  String get modelDeleted => '翻译模型已删除';

  @override
  String get stats => '统计';

  @override
  String get statsD => '复制学习数据（粘贴前不会离开本机）';

  @override
  String get statsCopy => '复制';

  @override
  String get statsCopied => '已复制为 JSON';

  @override
  String get drawnNote => '示意图 · 实拍照片即将更新';

  @override
  String get aiNote => 'AI 生成图片 · 实拍照片即将更新';

  @override
  String get editedNote => '招牌文字为学习而修改';

  @override
  String scopeEmptyCta(String scope) {
    return '$scope里暂时没有卡片 · 学习全部卡片';
  }

  @override
  String get scopeEmptyHint => '这里暂时没有可学习的卡片。';

  @override
  String get deckNothingDue => '这个卡组暂时没有要学习的卡片。';

  @override
  String photoCredit(String author, String license) {
    return '照片：$author · $license';
  }

  @override
  String photoLine(String credit) {
    return '照片：$credit';
  }

  @override
  String get publicDomain => '公有领域';

  @override
  String get modelPairEn => '韩语 → 英语';

  @override
  String get modelPairZh => '韩语 → 中文';

  @override
  String get actFlip => '翻面';

  @override
  String get savedDone => '已保存 ✓';

  @override
  String get brandTag => '品牌';

  @override
  String get brandSuffix => '品牌';

  @override
  String get obBrand => 'GS25、한솥这类是品牌名。卡片上写的是这是什么样的店，并带有这个标记。';
}
