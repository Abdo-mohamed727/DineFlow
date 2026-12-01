import 'package:dineflow/core/usecases/result.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_reply_entity.dart';
import 'package:dineflow/features/assistant/domain/repo/assistant_repository_interface.dart';
import 'package:dineflow/features/assistant/domain/usecase/send_assistant_message_usecase.dart';
import 'package:dineflow/features/assistant/presentation/view_model/cubit/assistant_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sends and retains only the latest 20 conversation messages', () async {
    final repository = _AssistantRepositoryFake();
    final cubit = AssistantCubit(SendAssistantMessageUseCase(repository));

    for (var index = 0; index < 11; index++) {
      await cubit.sendMessage('Question $index');
    }

    expect(repository.lastMessages, hasLength(20));
    expect(repository.lastMessages.last.content, 'Question 10');
    expect(cubit.messages, hasLength(20));
    expect(cubit.messages.last.content, 'Reply');
    expect(
      cubit.state.maybeWhen(
        loaded: (messages) => messages.length == 20,
        orElse: () => false,
      ),
      isTrue,
    );

    await cubit.close();
  });
}

class _AssistantRepositoryFake implements AssistantRepositoryInterface {
  List<AssistantMessageEntity> lastMessages = const [];

  @override
  Future<Result<AssistantReplyEntity>> sendMessage(
    List<AssistantMessageEntity> messages,
  ) async {
    lastMessages = List.unmodifiable(messages);
    return const Success(AssistantReplyEntity(reply: 'Reply'));
  }
}
