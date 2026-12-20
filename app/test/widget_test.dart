import 'package:flutter_test/flutter_test.dart';

import 'package:image_recipe_generator/main.dart';

void main() {
  testWidgets('Home screen names the app and its three areas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ImageRecipeApp());

    expect(find.text('Image Recipe Generator'), findsWidgets);
    expect(find.text('Scan ingredients'), findsOneWidget);
    expect(find.text('My ingredients'), findsOneWidget);
    expect(find.text('Recipes you can cook'), findsOneWidget);
  });
}
