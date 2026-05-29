import 'dart:io';

void main() async {
  print('==================================================');
  print('🎂  PASTELERÍA PRO - AUTOMATIZADOR DE GITHUB  🎂');
  print('==================================================\n');

  try {
    // 1. Verificar si git está instalado
    final gitCheck = await Process.run('git', ['--version']);
    if (gitCheck.exitCode != 0) {
      _printError('Error: No se encontró "git" instalado o no está en las variables de entorno.');
      print('Por favor, instala Git (https://git-scm.com/) y vuelve a intentarlo.');
      exit(1);
    }
    print('✅ Git detectado correctamente: ${gitCheck.stdout.toString().trim()}');

    // 2. Verificar si el directorio actual es un repositorio Git
    final gitDir = Directory('.git');
    if (!await gitDir.exists()) {
      print('📦 Inicializando un nuevo repositorio Git local...');
      final initResult = await Process.run('git', ['init']);
      if (initResult.exitCode == 0) {
        print('✅ Repositorio Git inicializado localmente.');
      } else {
        _printError('No se pudo inicializar Git: ${initResult.stderr}');
        exit(1);
      }
    } else {
      print('ℹ️  Repositorio Git ya inicializado.');
    }

    // 3. Crear o verificar .gitignore
    final gitignore = File('.gitignore');
    if (!await gitignore.exists()) {
      print('📝 Creando archivo .gitignore estándar para Flutter...');
      await gitignore.writeAsString('''
# Archivos de Flutter y Dart
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub-cache/
.pub/
build/

# Archivos específicos de plataformas
/android/.gradle
/android/local.properties
/android/app/google-services.json
/ios/Flutter/Flutter.podspec
/ios/Flutter/Generated.xcconfig
/ios/Flutter/flutter_export_environment.sh
/ios/Pods/
/ios/.symlinks/

# Archivos de configuración de IDEs
.idea/
.vscode/
*.swp
*.swo
*~
''');
      print('✅ Archivo .gitignore creado con éxito.');
    }

    // 4. Agregar archivos al área de preparación (stage)
    print('\n🗂️  Agregando todos los archivos del proyecto al repositorio...');
    final addResult = await Process.run('git', ['add', '.']);
    if (addResult.exitCode == 0) {
      print('✅ Archivos agregados correctamente.');
    } else {
      _printError('Error al agregar los archivos: ${addResult.stderr}');
      exit(1);
    }

    // 5. Solicitar mensaje de Commit
    stdout.write('\n💬 Escribe el mensaje para el commit (Presiona ENTER para usar "Subida inicial"): ');
    String commitMsg = stdin.readLineSync()?.trim() ?? '';
    if (commitMsg.isEmpty) {
      commitMsg = 'Subida inicial de Pastelería Pro - App Flutter & Firebase';
    }

    print('💾 Creando commit local con el mensaje: "$commitMsg"...');
    final commitResult = await Process.run('git', ['commit', '-m', commitMsg]);
    print(commitResult.stdout);
    if (commitResult.exitCode != 0 && !commitResult.stdout.toString().contains('nothing to commit')) {
      _printError('Error al crear el commit: ${commitResult.stderr}');
      exit(1);
    }
    print('✅ Commit creado.');

    // 6. Asegurar que la rama principal sea 'main'
    await Process.run('git', ['branch', '-M', 'main']);

    // 7. Configurar servidor remoto (origin)
    final remoteCheck = await Process.run('git', ['remote', '-v']);
    String remoteUrl = '';

    if (remoteCheck.stdout.toString().contains('origin')) {
      print('\n🔗 Repositorio remoto "origin" ya configurado.');
      // Obtener la URL configurada
      final lines = remoteCheck.stdout.toString().split('\n');
      for (var line in lines) {
        if (line.contains('origin') && line.contains('(push)')) {
          remoteUrl = line.split(RegExp(r'\s+'))[1];
          print('   URL actual: $remoteUrl');
          break;
        }
      }

      stdout.write('👉 ¿Quieres cambiar la URL del repositorio remoto? (s/N): ');
      final cambiar = stdin.readLineSync()?.trim().toLowerCase();
      if (cambiar == 's' || cambiar == 'si') {
        remoteUrl = _askForRemoteUrl();
        await Process.run('git', ['remote', 'remove', 'origin']);
        final remoteAdd = await Process.run('git', ['remote', 'add', 'origin', remoteUrl]);
        if (remoteAdd.exitCode == 0) {
          print('✅ Repositorio remoto actualizado a: $remoteUrl');
        } else {
          _printError('Error al cambiar el repositorio remoto: ${remoteAdd.stderr}');
          exit(1);
        }
      }
    } else {
      remoteUrl = _askForRemoteUrl();
      final remoteAdd = await Process.run('git', ['remote', 'add', 'origin', remoteUrl]);
      if (remoteAdd.exitCode == 0) {
        print('✅ Repositorio remoto "origin" configurado como: $remoteUrl');
      } else if (remoteAdd.stderr.toString().contains('already exists')) {
        // Salvaguarda por si el check de arriba falló pero la rama remota existe
        final remoteSet = await Process.run('git', ['remote', 'set-url', 'origin', remoteUrl]);
        if (remoteSet.exitCode == 0) {
          print('✅ Repositorio remoto "origin" actualizado a: $remoteUrl');
        } else {
          _printError('Error al reconfigurar el repositorio remoto: ${remoteSet.stderr}');
          exit(1);
        }
      } else {
        _printError('Error al configurar el repositorio remoto: ${remoteAdd.stderr}');
        exit(1);
      }
    }

    // 8. Subir el proyecto a GitHub
    print('\n🚀 Subiendo el código a GitHub (git push -u origin main)...');
    print('⚠️  Nota: Si es la primera vez, podría solicitarte tus credenciales de GitHub.\n');

    // Usamos start en lugar de run para poder transmitir la salida en tiempo real
    final process = await Process.start('git', ['push', '-u', 'origin', 'main']);
    
    // Transmitir stdout y stderr
    stdout.addStream(process.stdout);
    stderr.addStream(process.stderr);

    final exitCode = await process.exitCode;
    if (exitCode == 0) {
      print('\n🎉 ================================================== 🎉');
      print('🚀 ¡PROYECTO SUBIDO A GITHUB CON ÉXITO!');
      print('🍰 Tu app Pastelería Pro ya está disponible online.');
      print('🎉 ================================================== 🎉');
    } else {
      print('\n❌ Hubo un error al subir el código.');
      print('💡 Sugerencia: Asegúrate de haber creado el repositorio en GitHub y de tener los permisos necesarios.');
    }

  } catch (e) {
    _printError('Ocurrió un error inesperado: $e');
  }
}

String _askForRemoteUrl() {
  while (true) {
    stdout.write('\n🌐 Ingresa la URL de tu repositorio de GitHub: \n(Ejemplo: https://github.com/tu-usuario/pasteleria_pro.git)\nURL: ');
    final url = stdin.readLineSync()?.trim() ?? '';
    if (url.isNotEmpty && (url.startsWith('https://github.com/') || url.startsWith('git@github.com:'))) {
      return url;
    }
    _printWarning('⚠️ URL inválida. Por favor, asegúrate de ingresar una URL válida de GitHub.');
  }
}

void _printError(String msg) {
  print('\x1B[31m$msg\x1B[0m');
}

void _printWarning(String msg) {
  print('\x1B[33m$msg\x1B[0m');
}
