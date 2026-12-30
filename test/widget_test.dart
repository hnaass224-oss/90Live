import 'package:flutter_test/flutter_test.dart';
import 'package:ninety_live/main.dart';

void main() {
  testWidgets('90Live home shows app name and sections', (tester) async {
    await tester.pumpWidget(const NinetyLiveApp());
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('90Live'), findsWidgets);
    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('المباريات'), findsWidgets);
  });
}
