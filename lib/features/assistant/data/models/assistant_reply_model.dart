import 'package:dineflow/features/assistant/domain/entity/assistant_reply_entity.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_suggestion_entity.dart';

class AssistantReplyModel {
  final String reply;
  final List<AssistantSuggestionModel> suggestions;

  const AssistantReplyModel({required this.reply, this.suggestions = const []});

  factory AssistantReplyModel.fromJson(Map<String, dynamic> json) {
    final reply = json['reply'];
    final rawSuggestions = json['suggestions'];

    if (reply is! String) {
      throw const FormatException('Assistant response is missing its reply.');
    }

    if (rawSuggestions != null && rawSuggestions is! List) {
      throw const FormatException('Assistant suggestions must be a list.');
    }

    return AssistantReplyModel(
      reply: reply,
      suggestions: (rawSuggestions as List<dynamic>? ?? const [])
          .map((item) {
            if (item is! Map) {
              throw const FormatException(
                'Assistant suggestion must be an object.',
              );
            }
            return AssistantSuggestionModel.fromJson(
              Map<String, dynamic>.from(item),
            );
          })
          .toList(growable: false),
    );
  }

  AssistantReplyEntity toEntity() => AssistantReplyEntity(
    reply: reply,
    suggestions: suggestions
        .map((suggestion) => suggestion.toEntity())
        .toList(),
  );
}

class AssistantSuggestionModel {
  final String productId;
  final String name;
  final num price;
  final int quantity;

  const AssistantSuggestionModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory AssistantSuggestionModel.fromJson(Map<String, dynamic> json) {
    const idKeys = [
      'itemId',
      'item_id',
      'productId',
      'product_id',
      'id',
      '_id',
    ];
    final idKey = idKeys.firstWhere(
      (key) => json[key] != null,
      orElse: () => '',
    );
    final rawId = idKey.isEmpty ? null : json[idKey];
    final name = json['name'];
    final rawPrice = json['price'];
    final price = switch (rawPrice) {
      num value => value,
      String value => num.tryParse(value),
      _ => null,
    };
    final quantity = json['quantity'];

    if (rawId == null || rawId.toString().trim().isEmpty) {
      throw FormatException(
        'Assistant suggestion id is missing or empty: $rawId. '
        'Checked keys in order: ${idKeys.join(', ')}. '
        'Received keys: ${json.keys.join(', ')}.',
      );
    }

    if (name is! String || name.trim().isEmpty) {
      throw FormatException(
        'Assistant suggestion name is invalid: $name '
        '(runtimeType: ${name.runtimeType}).',
      );
    }

    if (price == null || !price.isFinite) {
      throw FormatException(
        'Assistant suggestion price is invalid: $rawPrice '
        '(runtimeType: ${rawPrice.runtimeType}).',
      );
    }

    if (quantity is! num ||
        !quantity.isFinite ||
        quantity.toInt() != quantity ||
        quantity < 1) {
      throw FormatException(
        'Assistant suggestion quantity must be a whole number >= 1: '
        '$quantity (runtimeType: ${quantity.runtimeType}).',
      );
    }

    return AssistantSuggestionModel(
      productId: rawId.toString(),
      name: name,
      price: price,
      quantity: quantity.toInt(),
    );
  }

  AssistantSuggestionEntity toEntity() => AssistantSuggestionEntity(
    productId: productId,
    name: name,
    price: price,
    quantity: quantity,
  );
}
