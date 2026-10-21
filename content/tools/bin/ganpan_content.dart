import 'dart:io';

import 'package:ganpan_content/ganpan_content.dart';
import 'package:yaml/yaml.dart';

const _usage = '''
사용법: dart run bin/ganpan_content.dart <명령> [--root <content 디렉터리>]

명령:
  validate   categories.yaml과 entries/*.yaml 스키마·항목 규칙 검사
''';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first == '-h' || args.first == '--help') {
    stdout.write(_usage);
    exit(args.isEmpty ? 64 : 0);
  }
  final rootIdx = args.indexOf('--root');
  // 기본값: 이 스크립트(content/tools/bin/) 기준 content/
  final root = rootIdx >= 0 && rootIdx + 1 < args.length
      ? Directory(args[rootIdx + 1])
      : Directory.fromUri(Platform.script.resolve('../../'));

  switch (args.first) {
    case 'validate':
      exit(_validate(root));
    default:
      stderr.writeln('알 수 없는 명령: ${args.first}\n');
      stderr.write(_usage);
      exit(64);
  }
}

int _validate(Directory root) {
  final catFile = File('${root.path}/categories.yaml');
  final entriesDir = Directory('${root.path}/entries');
  if (!catFile.existsSync() || !entriesDir.existsSync()) {
    stderr.writeln('${root.path}에 categories.yaml 또는 entries/가 없다');
    return 66;
  }

  final entryFiles = <String, Object?>{};
  final files = entriesDir.listSync().whereType<File>().where((f) => f.path.endsWith('.yaml')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  try {
    for (final f in files) {
      entryFiles['entries/${f.uri.pathSegments.last}'] = loadYaml(f.readAsStringSync());
    }
    final issues = validateContent(ContentSource(
      categoriesFile: 'categories.yaml',
      categories: loadYaml(catFile.readAsStringSync()),
      entryFiles: entryFiles,
    ));
    final count = entryFiles.values.whereType<List<Object?>>().fold(0, (n, l) => n + l.length);
    if (issues.isEmpty) {
      stdout.writeln('✓ validate 통과: 항목 $count개, 파일 ${files.length}개');
      return 0;
    }
    for (final i in issues) {
      stderr.writeln('✗ $i');
    }
    stderr.writeln('문제 ${issues.length}개');
    return 1;
  } on YamlException catch (e) {
    stderr.writeln('✗ YAML 파싱 실패: $e');
    return 1;
  }
}
