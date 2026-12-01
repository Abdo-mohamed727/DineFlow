import 'package:dineflow/features/assistant/domain/entity/assistant_suggestion_entity.dart';

enum AssistantMessageRole { user, assistant }

class AssistantMessageEntity {
  final AssistantMessageRole role;
  final String content;
  final List<AssistantSuggestionEntity> suggestions;

  const AssistantMessageEntity({
    required this.role,
    required this.content,
    this.suggestions = const [],
  });
}
