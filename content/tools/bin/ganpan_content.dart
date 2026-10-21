import 'dart:convert';
import 'dart:io';

import 'package:ganpan_content/ganpan_content.dart';
import 'package:yaml/yaml.dart';

const _usage = '''
사용법: dart run bin/ganpan_content.dart <명령> [--root <content 디렉터리>]

명령:
  validate                        categories.yaml, entries/*.yaml, images/images.yaml 검사
  build --out <디렉터리> [--version N]
                                  개발용 내장 팩(entries·categories·images JSON + 사진·음성 복사)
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
      case 'build':
        final out = opt('--out');
        if (out == null) {
          stderr.writeln('build에는 --out이 필요하다\n');
          stderr.write(_usage);
          exit(64);
        }
        exit(_build(root, Directory(out), int.parse(opt('--version') ?? '0')));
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

int _build(Directory root, Directory out, int version) {
  final src = _load(root);
  if (src == null) return 66;
  final PackOutput pack;
  try {
    pack = buildPack(src, audioFiles: _names(Directory('${root.path}/audio')), version: version);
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
  stdout.writeln('✓ build: ${out.path} (JSON ${pack.json.length}개, 파일 ${pack.copies.length}개, version $version)');
  return 0;
}
