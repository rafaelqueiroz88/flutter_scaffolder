import 'dart:io';

void main(List<String> args) async {
  // 1. Processar argumentos CLI
  if (args.isEmpty) {
    _printUsage();
    exit(1);
  }

  String? rawResource;
  String suffix = 'view'; // Valor padrão caso o argumento não seja informado
  String widgetType = 'stateless'; // Valor padrão ('stateless' ou 'stateful')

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
    print('❌ Erro: Por favor, informe o nome do recurso.');
    _printUsage();
    exit(1);
  }

  // 2. Tratar casing
  final snakeCase = _toSnakeCase(rawResource);
  final pascalCase = _toPascalCase(rawResource);

  final suffixSnake = _toSnakeCase(suffix);
  final suffixPascal = _toPascalCase(suffix);

  // Pluralizar a pasta visual (ex: screen -> screens, view -> views)
  final viewDirName = suffixSnake.endsWith('s')
      ? suffixSnake
      : '${suffixSnake}s';

  final isStateful = widgetType == 'stateful';

  // 3. Caminho base
  final basePath = 'lib/app/resources/$snakeCase';

  // Pastas a serem criadas
  final directories = [
    '$basePath/labels',
    '$basePath/models',
    '$basePath/services',
    '$basePath/$viewDirName',
    '$basePath/widgets',
  ];

  print('🚀 Gerando recurso: $snakeCase...');
  print(
    '   - Sufixo: "$suffixSnake" | Pasta: "$viewDirName" | Tipo: "${isStateful ? 'StatefulWidget' : 'StatelessWidget'}"',
  );

  // 4. Criar as pastas se não existirem
  for (final dirPath in directories) {
    final dir = Directory(dirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
      print('  📁 Criado: $dirPath');
    }
  }

  // 5. Conteúdos dos arquivos

  // Arquivo Labels
  final labelsContent =
      '''
class ${pascalCase}${suffixPascal}Labels {
  // sample
  // static const sample = 'Sample';
}
''';

  // Arquivo Model
  final modelContent =
      '''
class $pascalCase {}
''';

  // Estrutura do Widget conforme o tipo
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

  // Arquivo View / Screen / Page
  final viewContent =
      '''
import 'package:flutter/material.dart';
import '../labels/${snakeCase}_${suffixSnake}_labels.dart';

$widgetCode
''';

  // 6. Criar os arquivos nos caminhos correspondentes
  await _createFile(
    '$basePath/labels/${snakeCase}_${suffixSnake}_labels.dart',
    labelsContent,
  );
  await _createFile('$basePath/models/$snakeCase.dart', modelContent);
  await _createFile(
    '$basePath/$viewDirName/${snakeCase}_$suffixSnake.dart',
    viewContent,
  );

  print('✨ Recurso "$snakeCase" gerado com sucesso!');
}

void _printUsage() {
  print('Exemplo de uso:');
  print('  dart run bin/scaffold.dart perfil_usuario');
  print('  dart run bin/scaffold.dart perfil_usuario --widget-suffix=screen');
  print(
    '  dart run bin/scaffold.dart perfil_usuario --widget-suffix=screen --widget-type=stateful',
  );
}

/// Utilitários para formatar textos (camel, pascal, snake)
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
    print('  📄 Criado: $path');
  } else {
    print('  ⚠️  Já existe (ignorado): $path');
  }
}
