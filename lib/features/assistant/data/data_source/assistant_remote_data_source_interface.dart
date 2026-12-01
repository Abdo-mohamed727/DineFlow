import 'package:dineflow/features/assistant/data/models/assistant_reply_model.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';

abstract interface class AssistantRemoteDataSource {
  Future<AssistantReplyModel> sendMessage(
    List<AssistantMessageEntity> messages,
  );
}
