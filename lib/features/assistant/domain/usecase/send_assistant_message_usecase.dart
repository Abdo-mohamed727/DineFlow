import 'package:dineflow/core/usecases/result.dart';
import 'package:dineflow/core/usecases/usecase.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_reply_entity.dart';
import 'package:dineflow/features/assistant/domain/repo/assistant_repository_interface.dart';
import 'package:injectable/injectable.dart';

final class SendAssistantMessageParams {
  final List<AssistantMessageEntity> messages;

  const SendAssistantMessageParams({required this.messages});
}

@lazySingleton
class SendAssistantMessageUseCase
    implements
        UseCase<Result<AssistantReplyEntity>, SendAssistantMessageParams> {
  final AssistantRepositoryInterface _repository;

  const SendAssistantMessageUseCase(this._repository);

  @override
  Future<Result<AssistantReplyEntity>> call(SendAssistantMessageParams params) {
    return _repository.sendMessage(params.messages);
  }
}
