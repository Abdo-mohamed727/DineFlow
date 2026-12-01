import 'package:dineflow/features/assistant/domain/entity/assistant_suggestion_entity.dart';

class AssistantReplyEntity {
  final String reply;
  final List<AssistantSuggestionEntity> suggestions;

  const AssistantReplyEntity({
    required this.reply,
    this.suggestions = const [],
  });
}
