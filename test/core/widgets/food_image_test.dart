import 'package:ada_rasa_foods/core/widgets/food_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const url = 'https://example.com/kottu.jpg';

void main() {
  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 320, height: 180, child: child),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a small photo fills its box (cover)', (tester) async {
    await show(tester, const FoodImage(imageUrl: url));

    expect(find.byType(WholePhoto), findsNothing);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.cover);
  });

  testWidgets('no link shows the soft orange food box', (tester) async {
    await show(tester, const FoodImage(imageUrl: ''));

    expect(find.byIcon(Icons.fastfood_rounded), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('wholePhoto shows the sharp photo whole (contain)',
      (tester) async {
    await show(tester, const FoodImage(imageUrl: url, wholePhoto: true));

    expect(find.byType(WholePhoto), findsOneWidget);
    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    expect(images, hasLength(2));
    expect(images.last.fit, BoxFit.contain);
  });

  testWidgets('wholePhoto fills the sides with a blurred copy',
      (tester) async {
    await show(tester, const FoodImage(imageUrl: url, wholePhoto: true));

    final blurred = find.descendant(
      of: find.byType(ImageFiltered),
      matching: find.byKey(const Key('whole-photo-blur')),
    );
    expect(blurred, findsOneWidget);
    expect(tester.widget<Image>(blurred).fit, BoxFit.cover);
  });

  testWidgets('a broken whole photo shows the food box only once',
      (tester) async {
    await show(tester, const FoodImage(imageUrl: url, wholePhoto: true));

    expect(find.byIcon(Icons.fastfood_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WholePhoto puts the given key on the sharp photo',
      (tester) async {
    await show(
      tester,
      const WholePhoto(
        image: NetworkImage(url),
        photoKey: Key('my-photo'),
        fallback: SizedBox.shrink(),
      ),
    );

    final sharp = tester.widget<Image>(find.byKey(const Key('my-photo')));
    expect(sharp.fit, BoxFit.contain);
  });
}