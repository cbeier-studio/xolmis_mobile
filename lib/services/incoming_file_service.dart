import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Represents a file delivered to Xolmis from an external app via Android
/// intents or iOS document open / share flows.
class IncomingFile {
  /// Local path to the staged readable copy of the incoming file.
  final String path;

  /// Original user-facing file name, when available.
  final String fileName;

  /// Creates an [IncomingFile] descriptor.
  const IncomingFile({
    required this.path,
    required this.fileName,
  });

  /// Parses a platform channel payload into an [IncomingFile].
  ///
  /// Accepts either a map containing `path` (and optional `fileName`) or a
  /// plain file path string. Returns `null` when the payload does not contain
  /// a non-empty path.
  static IncomingFile? fromPlatformPayload(dynamic payload) {
    if (payload is String) {
      final trimmed = payload.trim();
      if (trimmed.isEmpty) return null;
      return IncomingFile(path: trimmed, fileName: p.basename(trimmed));
    }

    if (payload is Map) {
      final rawPath = payload['path']?.toString().trim();
      if (rawPath == null || rawPath.isEmpty) return null;

      final rawFileName = payload['fileName']?.toString().trim();
      final resolvedFileName =
          (rawFileName != null && rawFileName.isNotEmpty)
              ? rawFileName
              : p.basename(rawPath);

      return IncomingFile(path: rawPath, fileName: resolvedFileName);
    }

    return null;
  }
}

/// Service that receives incoming JSON files from native Android and iOS
/// platform channels on cold start and while the app is already running.
class IncomingFileService {
  /// Method channel name used to query an initial file from a cold launch.
  static const String methodChannelName = 'studio.cbeier.xolmis/incoming_file';

  /// Event channel name used to stream incoming files on warm launches.
  static const String eventChannelName =
      'studio.cbeier.xolmis/incoming_file_events';

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;
  Stream<IncomingFile>? _incomingFilesStream;

  /// Creates an [IncomingFileService] with optional channel overrides for tests.
  IncomingFileService({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _methodChannel = methodChannel ?? const MethodChannel(methodChannelName),
       _eventChannel = eventChannel ?? const EventChannel(eventChannelName);

  /// Returns the initial incoming file that launched the app, if any.
  ///
  /// Returns `null` when the app was launched normally or when running on a
  /// platform without the native incoming-file bridge.
  Future<IncomingFile?> getInitialFile() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return null;
    }

    try {
      final payload = await _methodChannel.invokeMethod<dynamic>(
        'getInitialFile',
      );
      return IncomingFile.fromPlatformPayload(payload);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error) {
      debugPrint('[IncomingFileService] Failed to read initial file: $error');
      return null;
    }
  }

  /// Broadcast stream of files opened while the app is running.
  Stream<IncomingFile> get incomingFiles {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return const Stream<IncomingFile>.empty();
    }

    _incomingFilesStream ??= _eventChannel
        .receiveBroadcastStream()
        .map(IncomingFile.fromPlatformPayload)
        .where((file) => file != null)
        .cast<IncomingFile>()
        .handleError((Object error) {
          debugPrint('[IncomingFileService] Event stream error: $error');
        });

    return _incomingFilesStream!;
  }

  /// Deletes a staged incoming file copy once processing is finished.
  Future<void> deleteStagedFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      debugPrint(
        '[IncomingFileService] Failed to delete staged file $filePath: $error',
      );
    }
  }
}
