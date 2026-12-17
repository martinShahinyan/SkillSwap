import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skillswap/screens/auth_screens.dart';

void main() {
  testWidgets('login screen follows the Armenian reference layout',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('SkillSwap'), findsOneWidget);
    expect(find.text('Էլ. հասցե'), findsOneWidget);
    expect(find.text('Գաղտնաբառ'), findsOneWidget);
    expect(find.text('Մուտք'), findsOneWidget);
    expect(find.text('Հաշիվ չունե՞ք'), findsOneWidget);
    expect(find.text('Գրանցվել'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('registration navigation and validation work', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Գրանցվել'));
    await tester.pumpAndSettle();
    expect(find.text('Գրանցում'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Գրանցվել'));
    await tester.pumpAndSettle();
    expect(find.text('Անուն պարտադիր է'), findsOneWidget);
    expect(find.text('Մուտքագրեք էլ. հասցեն'), findsOneWidget);
    expect(find.text('Գաղտնաբառը պետք է լինի առնվազն 6 նիշ'), findsOneWidget);
  });
}
