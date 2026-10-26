import 'dart:convert';
import 'dart:io';

import 'package:ganpan_content/ganpan_content.dart';
import 'package:ganpan_core/ganpan_core.dart' show PackManifest;
import 'package:yaml/yaml.dart';

const _usage = '''
사용법: dart run bin/ganpan_content.dart <명령> [--root <content 디렉터리>]

명령:
  validate                        categories.yaml, entries/*.yaml, images/images.yaml 검사
  build --out <디렉터리> [--version N] [--manifest <파일> --min-app x.y.z] [--release]
                                  팩(entries·categories·images JSON + 사진·음성 복사 + pack_index.json 해시 목록).
                                  --manifest를 주면 서버용 manifest.json(경로 v{N}/…)도 쓴다(N ≥ 1).
                                  --release: 청취 검수(reviewed)한 음성만 넣는다(나머지는 앱이 기기 음성으로)
  evaluate [--update-baseline]    eval/signs.csv를 앱과 같은 매처로 채점, eval/baseline.json보다 낮으면 실패
  voice [--yes] [--limit N] [--only id,id] [--delay-ms 1500]
                                  바뀐 팩 음성만 계획(기본: 출력만). --yes면 Typecast로 생성 → audio/*.m4a, audio/index.json
  voice --mark-reviewed all|id,id 청취 검수한 클립을 reviewed로
  voice --adopt-existing --only id,id
                                  같은 설정·같은 글자로 이미 만든 파일을 index.json에 등록(다시 만들지 않게)
''';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first == '-h' || args.first == '--help') {
    stdout.write(_usage);
    exit(args.isEmpty ? 64 : 0);
  }
  String? opt(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  // 기본값: 이 스크립트(content/tools/bin/) 기준 content/
  final root = Directory(opt('--root') ?? Directory.fromUri(Platform.script.resolve('../../')).path);

  try {
    switch (args.first) {
      case 'validate':
        exit(_validate(root));
      case 'voice':
        exit(await _voice(root, args));
      case 'evaluate':
        exit(_evaluate(root, update: args.contains('--update-baseline')));
      case 'build':
        final out = opt('--out');
        if (out == null) {
          stderr.writeln('build에는 --out이 필요하다\n');
          stderr.write(_usage);
          exit(64);
        }
        exit(_build(root, Directory(out), int.parse(opt('--version') ?? '0'),
            manifest: opt('--manifest'), minApp: opt('--min-app') ?? '0.1.0', release: args.contains('--release')));
      default:
        stderr.writeln('알 수 없는 명령: ${args.first}\n');
        stderr.write(_usage);
        exit(64);
    }
  } on YamlException catch (e) {
    stderr.writeln('✗ YAML 파싱 실패: $e');
    exit(1);
  }
}

ContentSource? _load(Directory root) {
  final catFile = File('${root.path}/categories.yaml');
  final entriesDir = Directory('${root.path}/entries');
  if (!catFile.existsSync() || !entriesDir.existsSync()) {
    stderr.writeln('${root.path}에 categories.yaml 또는 entries/가 없다');
    return null;
  }
  final files = entriesDir.listSync().whereType<File>().where((f) => f.path.endsWith('.yaml')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final stopsYaml = File('${root.path}/stops.yaml');
  final imagesYaml = File('${root.path}/images/images.yaml');
  final imagesDir = Directory('${root.path}/images');
  return ContentSource(
    categoriesFile: 'categories.yaml',
    categories: loadYaml(catFile.readAsStringSync()),
    entryFiles: {for (final f in files) 'entries/${f.uri.pathSegments.last}': loadYaml(f.readAsStringSync())},
    images: imagesYaml.existsSync() ? loadYaml(imagesYaml.readAsStringSync()) : null,
    imageFiles: imagesDir.existsSync() ? _names(imagesDir) : const {},
    stops: stopsYaml.existsSync() ? loadYaml(stopsYaml.readAsStringSync()) : null,
    stopFiles: _names(Directory('${root.path}/stops')),
  );
}

List<File> _files(Directory d, List<String> exts) => d.existsSync()
    ? d.listSync().whereType<File>().where((f) => exts.any(f.path.toLowerCase().endsWith)).toList()
    : const [];

Set<String> _names(Directory d) =>
    d.existsSync() ? {for (final f in d.listSync().whereType<File>()) f.uri.pathSegments.last} : const {};

int _validate(Directory root) {
  final src = _load(root);
  if (src == null) return 66;
  final all = validateContent(src);
  final errors = all.where((i) => !i.warning).toList();
  final warnings = all.where((i) => i.warning).toList();
  final count = src.entryFiles.values.whereType<List<Object?>>().fold(0, (n, l) => n + l.length);
  if (warnings.isNotEmpty) stdout.writeln('! 경고 ${warnings.length}개 (예: ${warnings.first})');
  final voiceIndex = readVoiceIndex(File('${root.path}/audio/index.json'));
  final unreviewed = voiceIndex.values.where((r) => !r.reviewed).length;
  if (unreviewed > 0) stdout.writeln('! 청취 검수 전 음성 $unreviewed개(voice --mark-reviewed, 출시 빌드 전에 0이어야 한다)');
  final audio = _files(Directory('${root.path}/audio'), const ['.m4a']);
  final images = _files(Directory('${root.path}/images'), const ['.jpg', '.jpeg', '.png', '.webp']);
  for (final w in sizeBudgetWarnings(
    audioBytes: audio.fold(0, (n, f) => n + f.lengthSync()),
    imageBytes: images.fold(0, (n, f) => n + f.lengthSync()),
    imageCount: images.length,
  )) {
    stdout.writeln('! 크기 예산 초과: $w');
  }
  if (errors.isEmpty) {
    stdout.writeln('✓ validate 통과: 항목 $count개, 파일 ${src.entryFiles.length}개');
    return 0;
  }
  for (final i in errors) {
    stderr.writeln('✗ $i');
  }
  stderr.writeln('문제 ${errors.length}개');
  return 1;
}

int _build(Directory root, Directory out, int version,
    {String? manifest, required String minApp, required bool release}) {
  if (manifest != null && version < 1) {
    stderr.writeln('--manifest에는 --version 1 이상이 필요하다');
    return 64;
  }
  final src = _load(root);
  if (src == null) return 66;
  final PackOutput pack;
  try {
    var audio = _names(Directory('${root.path}/audio'));
    if (release) {
      final index = readVoiceIndex(File('${root.path}/audio/index.json'));
      final kept = reviewedClips(audio, index);
      final dropped = audio.where((n) => n.endsWith('.m4a')).length - kept.length;
      if (dropped > 0) stdout.writeln('! 청취 검수 안 된 음성 $dropped개는 빼고 빌드(앱은 기기 음성으로 읽는다)');
      audio = kept;
    }
    pack = buildPack(src, audioFiles: audio, version: version);
  } on StateError catch (e) {
    stderr.writeln('✗ ${e.message}');
    return 1;
  }
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);
  const enc = JsonEncoder.withIndent(' ');
  for (final MapEntry(key: name, value: json) in pack.json.entries) {
    File('${out.path}/$name').writeAsStringSync('${enc.convert(json)}\n');
  }
  for (final MapEntry(key: dest, value: from) in pack.copies.entries) {
    final f = File('${out.path}/$dest')..parent.createSync(recursive: true);
    File('${root.path}/$from').copySync(f.path);
  }
  final files = hashPackDir(out);
  File('${out.path}/$packIndexFile').writeAsStringSync('${enc.convert(packIndexJson(version, files))}\n');
  if (manifest != null) {
    final m = manifestJson(
      version: version,
      minAppVersion: minApp,
      locales: const ['en', 'zh-Hans'],
      files: files,
      publishedAt: DateTime.now(),
    );
    PackManifest.parse(m); // 앱과 같은 규칙으로 한 번 더 확인
    File(manifest)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('${enc.convert(m)}\n');
    stdout.writeln('✓ manifest: $manifest (파일 ${files.length}개)');
  }
  stdout.writeln('✓ build: ${out.path} (JSON ${pack.json.length}개, 파일 ${pack.copies.length}개, version $version)');
  return 0;
}

int _evaluate(Directory root, {required bool update}) {
  final src = _load(root);
  if (src == null) return 66;
  final csv = File('${root.path}/eval/signs.csv');
  if (!csv.existsSync()) {
    stderr.writeln('${csv.path}가 없다');
    return 66;
  }
  final List<EvalCase> cases;
  try {
    cases = parseEvalCsv(csv.readAsStringSync());
  } on FormatException catch (e) {
    stderr.writeln('✗ signs.csv: ${e.message}');
    return 1;
  }
  final report = evaluate(parseModels(src).entries, cases);
  final pct = (report.rate * 100).toStringAsFixed(1);
  for (final f in report.failures) {
    stdout.writeln('  ✗ $f');
  }
  final baseFile = File('${root.path}/eval/baseline.json');
  if (update) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final b = Baseline(rate: double.parse(report.rate.toStringAsFixed(4)), total: report.total, updated: today);
    baseFile.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(b.toJson())}\n');
    stdout.writeln('✓ 기준선 갱신: $pct% (${report.correct}/${report.total})');
    return 0;
  }
  if (!baseFile.existsSync()) {
    stderr.writeln('${baseFile.path}가 없다(처음이면 --update-baseline)');
    return 66;
  }
  final base = Baseline.fromJson(jsonDecode(baseFile.readAsStringSync()) as Map<String, Object?>);
  final basePct = (base.rate * 100).toStringAsFixed(1);
  if (!base.passes(report)) {
    stderr.writeln('✗ 성공률 $pct% (${report.correct}/${report.total}) < 기준선 $basePct%');
    return 1;
  }
  stdout.writeln('✓ evaluate: $pct% (${report.correct}/${report.total}), 기준선 $basePct%');
  return 0;
}

Future<int> _voice(Directory root, List<String> args) async {
  String? opt(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final src = _load(root);
  if (src == null) return 66;
  final cfg = VoiceConfig.fromJson(jsonDecode(File('${root.path}/voice.json').readAsStringSync()) as Map<String, Object?>);
  final audioDir = Directory('${root.path}/audio')..createSync(recursive: true);
  final indexFile = File('${audioDir.path}/index.json');
  final index = readVoiceIndex(indexFile);

  final mark = opt('--mark-reviewed');
  if (mark != null) {
    final ids = mark == 'all' ? null : mark.split(',').toSet();
    var n = 0;
    for (final k in index.keys.toList()) {
      final r = index[k]!;
      if (r.reviewed || (ids != null && !ids.contains(k.substring(0, k.lastIndexOf('_'))))) continue;
      index[k] = VoiceRecord(key: r.key, chars: r.chars, generatedAt: r.generatedAt, reviewed: true);
      n++;
    }
    writeVoiceIndex(indexFile, index);
    stdout.writeln('✓ reviewed로 표시: $n개');
    return 0;
  }

  final only = opt('--only')?.split(',').toSet();
  final entries = parseModels(src).entries.where((e) => only == null || only.contains(e.id)).toList();
  final files = _names(audioDir);
  var jobs = planVoice(cfg, entries, index, files);
  final limit = int.tryParse(opt('--limit') ?? '');
  if (limit != null && jobs.length > limit) jobs = jobs.sublist(0, limit);
  if (args.contains('--adopt-existing')) {
    if (only == null) {
      stderr.writeln('--adopt-existing은 --only로 글자를 확인한 항목만 지정한다');
      return 64;
    }
    var n = 0;
    for (final j in jobs.where((j) => files.contains(j.file))) {
      index[j.file] = VoiceRecord(key: j.key, chars: j.text.runes.length, generatedAt: 'adopted', reviewed: false);
      n++;
    }
    writeVoiceIndex(indexFile, index);
    stdout.writeln('✓ 기존 파일 등록: $n개');
    return 0;
  }
  final chars = jobs.fold(0, (n, j) => n + j.text.runes.length);
  stdout.writeln('계획: 클립 ${jobs.length}개, $chars자 (목소리 ${cfg.voiceId}, ${cfg.model})');
  for (final j in jobs.take(10)) {
    stdout.writeln('  $j');
  }
  if (jobs.length > 10) stdout.writeln('  … 외 ${jobs.length - 10}개');
  if (!args.contains('--yes')) {
    stdout.writeln('(출력만 함. 생성하려면 --yes — 크레딧을 쓴다)');
    return 0;
  }
  if (jobs.isEmpty) return 0;

  final key = typecastKey(root.parent);
  if (key == null) {
    stderr.writeln('TYPECAST_API_KEY(환경변수 또는 저장소 루트 .env.local)가 없다');
    return 66;
  }
  final delay = Duration(milliseconds: int.tryParse(opt('--delay-ms') ?? '') ?? 1500);
  final synth = TypecastSynth(cfg, apiKey: key);
  final encoder = AfconvertEncoder();
  var done = 0;
  try {
    for (final j in jobs) {
      done += await runVoiceJobs(
        [j],
        synth: synth,
        encoder: encoder,
        write: (f, b) async => File('${audioDir.path}/$f').writeAsBytesSync(b),
        onDone: (f, r) {
          index[f] = r;
          writeVoiceIndex(indexFile, index); // 중간에 끊겨도 진행이 남게
        },
        now: () => DateTime.now().toUtc().toIso8601String(),
      );
      stdout.writeln('  ✓ ${j.file}');
      if (done < jobs.length) await Future<void>.delayed(delay);
    }
  } catch (e) {
    stderr.writeln('✗ $done/${jobs.length}개 만들고 멈춤: $e');
    return 1;
  }
  stdout.writeln('✓ voice: $done개 생성(reviewed=false → 청취 검수 후 --mark-reviewed)');
  return 0;
}
