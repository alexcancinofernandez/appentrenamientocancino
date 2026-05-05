import 'dart:io';

// Colores ANSI para la terminal
const String greenColor  = '\x1B[32m';
const String redColor    = '\x1B[31m';
const String yellowColor = '\x1B[33m';
const String resetColor  = '\x1B[0m';

void main() async {
  print('$yellowColor'
        '=======================================================\n'
        '  Uso: dart enviargithub.dart\n'
        '=======================================================$resetColor');
  print('🚀 Agente GitHub listo');

  bool success = false;
  do {
    success = await uploadToGithub();
    if (!success) {
      stdout.write('¿Reintentar? (s/n): ');
      final retry = stdin.readLineSync()?.toLowerCase() ?? 'n';
      if (retry != 's') break;
    }
  } while (!success);

  if (success) {
    print('$greenColor🎉 Proceso completado.$resetColor');
  } else {
    print('${redColor}😕 Proceso cancelado.$resetColor');
  }
}

Future<bool> uploadToGithub() async {
  try {
    // 1. Pedir el link del repositorio
    stdout.write('📎 Pega tu link de repositorio GitHub: ');
    final repoUrl = stdin.readLineSync()?.trim();

    if (repoUrl == null ||
        repoUrl.isEmpty ||
        !repoUrl.startsWith('https://github.com/')) {
      print('${redColor}Error: URL de repositorio no válida.$resetColor');
      return false;
    }

    // 2. git init si no existe .git
    if (!await Directory('.git').exists()) {
      await runCommand('git', ['init'], 'Inicializando repositorio Git...');
    }

    // 3. Crear .gitignore si no existe
    final gitignoreFile = File('.gitignore');
    if (!await gitignoreFile.exists()) {
      print('$yellowColor.gitignore no encontrado. Creando uno...$resetColor');
      await gitignoreFile.writeAsString(gitignoreContent);
      print('$greenColor.gitignore creado exitosamente.$resetColor');
    }

    // 4. Configurar remote origin
    final result = await Process.run('git', ['remote']);
    final remotes = (result.stdout as String)
        .split('\n')
        .map((r) => r.trim())
        .toList();

    if (remotes.contains('origin')) {
      await runCommand(
        'git', ['remote', 'set-url', 'origin', repoUrl],
        'Actualizando URL del remote origin...',
      );
    } else {
      await runCommand(
        'git', ['remote', 'add', 'origin', repoUrl],
        'Añadiendo nuevo remote origin...',
      );
    }

    // 5. Git add
    await runCommand('git', ['add', '.'], 'Agregando archivos al staging...');

    // 6. Git commit
    stdout.write("📝 Mensaje del commit (Enter para usar 'update'): ");
    String commitMessage = stdin.readLineSync()?.trim() ?? '';
    if (commitMessage.isEmpty) commitMessage = 'update';
    await runCommand(
      'git', ['commit', '-m', commitMessage], 'Creando commit...',
    );

    // 7. Branch + push
    await runCommand(
      'git', ['branch', '-M', 'main'], 'Renombrando branch a main...',
    );
    await runCommand(
      'git', ['push', '-u', 'origin', 'main', '--force'], 'Subiendo a GitHub...',
    );

    print('\n$greenColor✅ Proyecto subido exitosamente$resetColor');
    print('🔗 $repoUrl');
    return true;

  } catch (e) {
    print('${redColor}Ocurrió un error: ${e.toString()}$resetColor');
    return false;
  }
}

Future<void> runCommand(
  String command,
  List<String> args,
  String message,
) async {
  print('\n$yellowColor$message$resetColor');
  print('$yellowColor\$ $command ${args.join(' ')}$resetColor');

  final process = await Process.start(
    command,
    args,
    mode: ProcessStartMode.inheritStdio,
  );

  final exitCode = await process.exitCode;

  if (exitCode != 0) {
    throw Exception(
      'El comando "$command ${args.join(' ')}" '
      'falló con código de salida $exitCode.',
    );
  }
}

const String gitignoreContent = r'''
# Flutter
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
build/
*.g.dart
*.freezed.dart

# Firebase — NO subir estas claves
google-services.json
firebase_options.dart
.firebase/
.firebaserc

# IDE
.idea/
.vscode/
*.iml

# OS
.DS_Store
Thumbs.db
''';