import 'package:flutter_test/flutter_test.dart';
import 'package:nearus/main.dart';

void main() {
  testWidgets('scaffold app builds', (tester) async {
    await tester.pumpWidget(const NearUsBootstrapApp());
    expect(find.text('NearUs'), findsOneWidget);
  });
}
