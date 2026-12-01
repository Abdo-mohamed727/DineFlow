import 'package:dineflow/core/usecases/result.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_reply_entity.dart';

abstract interface class AssistantRepositoryInterface {
  Future<Result<AssistantReplyEntity>> sendMessage(
    List<AssistantMessageEntity> messages,
  );
}
