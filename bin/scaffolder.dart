import 'dart:io';

void main(List<String> args) async {
  if (args.isEmpty) {
    _printUsage();
    exit(1);
  }

  String? rawResource;
  String suffix = 'view';
  String widgetType = 'stateless';

  for (final arg in args) {
    if (arg.startsWith('--widget-suffix=') ||
        arg.startsWith('--widget-sufix=')) {
      final parts = arg.split('=');
      if (parts.length > 1 && parts[1].trim().isNotEmpty) {
        suffix = parts[1].trim().toLowerCase();
      }
    } else if (arg.startsWith('--widget-type=') || arg.startsWith('--type=')) {
      final parts = arg.split('=');
      if (parts.length > 1 && parts[1].trim().isNotEmpty) {
        widgetType = parts[1].trim().toLowerCase();
      }
    } else if (!arg.startsWith('--')) {
      rawResource = arg;
    }
  }

  if (rawResource == null || rawResource.isEmpty) {
    print('❌ Error: Resource name is needed');
    _printUsage();
    exit(1);
  }

  final snakeCase = _toSnakeCase(rawResource);
  final pascalCase = _toPascalCase(rawResource);

  final suffixSnake = _toSnakeCase(suffix);
  final suffixPascal = _toPascalCase(suffix);

  final viewDirName = suffixSnake.endsWith('s')
      ? suffixSnake
      : '${suffixSnake}s';

  final isStateful = widgetType == 'stateful';
  final basePath = 'lib/app/resources/$snakeCase';

  final directories = [
    '$basePath/labels',
    '$basePath/models',
    '$basePath/services',
    '$basePath/$viewDirName',
    '$basePath/widgets',
    '$basePath/providers',
  ];

  print('🚀 Building resources for: $snakeCase...');
  print(
    '   - Sufix: "$suffixSnake" | Directory: "$viewDirName" | Widget Type: "${isStateful ? 'StatefulWidget' : 'StatelessWidget'}"',
  );

  for (final dirPath in directories) {
    final dir = Directory(dirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
      print('  📁 built: $dirPath');
    }
  }

  final labelsContent =
      '''
class ${pascalCase}${suffixPascal}Labels {
  // sample
  // static const sample = 'Sample';
}
''';

  final modelContent =
      '''
class $pascalCase {}
''';

  final String widgetCode;
  if (isStateful) {
    widgetCode =
        '''
class $pascalCase$suffixPascal extends StatefulWidget {
  const $pascalCase$suffixPascal({super.key});

  @override
  State<$pascalCase$suffixPascal> createState() => _${pascalCase}${suffixPascal}State();
}

class _${pascalCase}${suffixPascal}State extends State<$pascalCase$suffixPascal> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}''';
  } else {
    widgetCode =
        '''
class $pascalCase$suffixPascal extends StatelessWidget {
  const $pascalCase$suffixPascal({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}''';
  }

  final viewContent =
      '''
import 'package:flutter/material.dart';
import '../labels/${snakeCase}_${suffixSnake}_labels.dart';

$widgetCode
''';

  await _createFile(
    '$basePath/labels/${snakeCase}_${suffixSnake}_labels.dart',
    labelsContent,
  );
  await _createFile('$basePath/models/$snakeCase.dart', modelContent);
  await _createFile(
    '$basePath/$viewDirName/${snakeCase}_$suffixSnake.dart',
    viewContent,
  );

  print('✨ Resource "$snakeCase" successfuly done!');
}

void _printUsage() {
  print('Help:');
  print('  dart run bin/scaffolder.dart user_profile');
  print('  dart run bin/scaffolder.dart user_profile --widget-suffix=page');
  print(
    '  dart run bin/scaffolder.dart user_profile --widget-suffix=screen --widget-type=stateful',
  );
}

String _toSnakeCase(String text) {
  return text
      .replaceAllMapped(RegExp(r'([A-Z])'), (match) => '_${match.group(1)}')
      .toLowerCase()
      .replaceAll(RegExp(r'^_'), '')
      .replaceAll(RegExp(r'[-\s]+'), '_');
}

String _toPascalCase(String text) {
  return text
      .split(RegExp(r'[_\-\s]+'))
      .map(
        (word) => word.isNotEmpty
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '',
      )
      .join();
}

Future<void> _createFile(String path, String content) async {
  final file = File(path);
  if (!await file.exists()) {
    await file.writeAsString(content);
    print('  📄 Created: $path');
  } else {
    print('  ⚠️  Already exists (ignored): $path');
  }
}
