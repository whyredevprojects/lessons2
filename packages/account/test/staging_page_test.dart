import 'package:account/account.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the pages for trying things out use the staging servers', () {
    bool staging(String page) => isStagingPage(Uri.parse(page));

    expect(staging('http://localhost:8080/#/text'), isTrue);
    expect(staging('https://archive-pr-1.lessons2.pages.dev/'), isTrue);
    expect(
      staging('https://app-staging.shiurim.torahlearningtools.com/'),
      isTrue,
    );

    expect(staging('https://app.shiurim.torahlearningtools.com/'), isFalse);
    expect(staging('https://lessons2.pages.dev/'), isFalse);
    // An installed app has no page.
    expect(staging('file:///'), isFalse);
  });
}
