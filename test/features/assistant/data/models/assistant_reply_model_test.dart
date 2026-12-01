import 'package:dineflow/features/assistant/data/models/assistant_reply_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses reply and cart-ready suggestions', () {
    final model = AssistantReplyModel.fromJson({
      'reply': 'Try this dish.',
      'suggestions': [
        {'itemId': 'dish-1', 'name': 'Soup', 'price': 12.5, 'quantity': 2},
      ],
    });

    expect(model.reply, 'Try this dish.');
    expect(model.suggestions, hasLength(1));
    expect(model.suggestions.single.productId, 'dish-1');
    expect(model.suggestions.single.name, 'Soup');
    expect(model.suggestions.single.price, 12.5);
    expect(model.suggestions.single.quantity, 2);
  });

  test('parses a numeric price from a string', () {
    final model = AssistantReplyModel.fromJson({
      'reply': 'Try this dish.',
      'suggestions': [
        {'itemId': 'dish-1', 'name': 'Soup', 'price': '12.5', 'quantity': 1},
      ],
    });

    expect(model.suggestions.single.price, 12.5);
  });

  test('reports missing id and received keys', () {
    expect(
      () => AssistantReplyModel.fromJson({
        'reply': 'Try this dish.',
        'suggestions': [
          {'name': 'Soup', 'price': 12.5, 'quantity': 1},
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(contains('id is missing or empty'), contains('Received keys')),
        ),
      ),
    );
  });

  test('rejects a quantity of zero with its received value', () {
    expect(
      () => AssistantReplyModel.fromJson({
        'reply': 'Try this dish.',
        'suggestions': [
          {'itemId': 'dish-1', 'name': 'Soup', 'price': 12.5, 'quantity': 0},
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(contains('quantity'), contains('0')),
        ),
      ),
    );
  });
}
