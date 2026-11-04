import 'package:flutter_test/flutter_test.dart';
import 'package:offline/src/service/folder_name.dart';

void main() {
  test('a tree URI shows the path inside its volume', () {
    expect(
      contentFolderName(
        Uri.parse(
          'content://com.android.externalstorage.documents/tree/'
          'primary%3AMusic%2FClasses',
        ),
      ),
      'Music/Classes',
    );
  });

  test('the root of a volume has a generic name', () {
    expect(
      contentFolderName(
        Uri.parse(
          'content://com.android.externalstorage.documents/tree/primary%3A',
        ),
      ),
      'Device storage',
    );
  });

  test('a URI without a tree uses its last segment', () {
    expect(
      contentFolderName(Uri.parse('content://provider/document/abc')),
      'abc',
    );
  });
}
