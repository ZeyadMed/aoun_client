import 'package:aoun_client/core/widgets/stateless/client_photo.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget photo(String? url) => MaterialApp(
    home: ClientPhoto(imageUrl: url, size: 42, fallback: const Text('م')),
  );

  testWidgets('shows the fallback when there is no photo', (tester) async {
    for (final url in [null, '']) {
      await tester.pumpWidget(photo(url));
      expect(find.text('م'), findsOneWidget);
      expect(find.byType(CachedNetworkImage), findsNothing);
    }
  });

  testWidgets('loads the photo from its url', (tester) async {
    await tester.pumpWidget(photo('https://x.test/a.jpg'));
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.imageUrl, 'https://x.test/a.jpg');
  });
}
