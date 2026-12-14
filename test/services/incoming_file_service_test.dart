import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xolmis/services/incoming_file_service.dart';

void main() {
  group('IncomingFile.fromPlatformPayload', () {
    test('parses map payload with path and fileName', () {
      final file = IncomingFile.fromPlatformPayload({
        'path': '/data/user/0/studio.cbeier.xolmis/files/incoming_files/123_inv.json',
        'fileName': 'inv.json',
      });

      expect(file, isNotNull);
      expect(
        file!.path,
        '/data/user/0/studio.cbeier.xolmis/files/incoming_files/123_inv.json',
      );
      expect(file.fileName, 'inv.json');
    });

    test('falls back to path basename when fileName is omitted or blank', () {
      final file = IncomingFile.fromPlatformPayload({
        'path': '/tmp/incoming_files/nests_export.json',
        'fileName': '   ',
      });

      expect(file, isNotNull);
      expect(file!.fileName, 'nests_export.json');
    });

    test('parses plain string path payload', () {
      final file = IncomingFile.fromPlatformPayload('/tmp/journals.json');

      expect(file, isNotNull);
      expect(file!.path, '/tmp/journals.json');
      expect(file.fileName, 'journals.json');
    });

    test('returns null for null, empty, or malformed payloads', () {
      expect(IncomingFile.fromPlatformPayload(null), isNull);
      expect(IncomingFile.fromPlatformPayload('   '), isNull);
      expect(IncomingFile.fromPlatformPayload({'path': ''}), isNull);
      expect(IncomingFile.fromPlatformPayload({'fileName': 'a.json'}), isNull);
      expect(IncomingFile.fromPlatformPayload(42), isNull);
    });
  });

  group('IncomingFileService.deleteStagedFile', () {
    test('deletes existing staged file and ignores missing files', () async {
      final service = IncomingFileService();
      final tempDir = await Directory.systemTemp.createTemp('xolmis_staged_test_');
      try {
        final staged = File('${tempDir.path}/staged.json');
        await staged.writeAsString('{}');
        expect(await staged.exists(), isTrue);

        await service.deleteStagedFile(staged.path);
        expect(await staged.exists(), isFalse);

        // Calling again on an already-deleted file should not throw.
        await service.deleteStagedFile(staged.path);
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}
