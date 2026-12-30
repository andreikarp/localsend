import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:localsend_isolates/rust/frb_generated.dart';
import 'package:path/path.dart' as p;

String? _rustCompilerVersion;

String? get rustCompilerVersion => _rustCompilerVersion;

Future<void> initRustLib() async {
  final config = RustLib.kDefaultExternalLibraryLoaderConfig;
  var ioDirectory = config.ioDirectory;

  if (Platform.isLinux) {
    final libDirectoryBesideExecutable = Directory(p.join(p.dirname(Platform.resolvedExecutable), 'lib'));
    final rustLibraryFile = File(p.join(libDirectoryBesideExecutable.path, 'lib${config.stem}.so'));
    if (rustLibraryFile.existsSync()) {
      ioDirectory = libDirectoryBesideExecutable.uri.toString();
    }
  }

  final externalLibrary = await loadExternalLibrary(
    ExternalLibraryLoaderConfig(
      stem: config.stem,
      ioDirectory: ioDirectory,
      webPrefix: config.webPrefix,
      wasmBindgenName: config.wasmBindgenName,
    ),
  );
  await RustLib.init(externalLibrary: externalLibrary);

  final version = externalLibrary.ffiDynamicLibrary.lookupFunction<ffi.Pointer<ffi.Char> Function(), ffi.Pointer<ffi.Char> Function()>(
    'localsend_rustc_version',
  );
  final bytes = version().cast<ffi.Uint8>();
  final codeUnits = <int>[];
  for (var i = 0; bytes[i] != 0; i++) {
    codeUnits.add(bytes[i]);
  }
  _rustCompilerVersion = String.fromCharCodes(codeUnits);
}
