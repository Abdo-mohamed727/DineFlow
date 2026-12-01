import 'package:dineflow/core/usecases/result.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dineflow/features/assistant/domain/usecase/send_assistant_message_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'assistant_state.dart';
part 'assistant_cubit.freezed.dart';

@injectable
class AssistantCubit extends Cubit<AssistantState> {
  static const int maxConversationMessages = 20;

  final SendAssistantMessageUseCase _sendAssistantMessageUseCase;
  List<AssistantMessageEntity> _messages = const [];

  AssistantCubit(this._sendAssistantMessageUseCase)
    : super(const AssistantState.initial());

  List<AssistantMessageEntity> get messages => List.unmodifiable(_messages);

  Future<void> sendMessage(String text) async {
    final content = text.trim();
    if (content.isEmpty || state is _Loading) return;

    _messages = _takeLast([
      ..._messages,
      AssistantMessageEntity(role: AssistantMessageRole.user, content: content),
    ]);
    emit(AssistantState.loading(messages: _messages));

    final result = await _sendAssistantMessageUseCase(
      SendAssistantMessageParams(messages: List.unmodifiable(_messages)),
    );

    switch (result) {
      case Success(data: final reply):
        _messages = _takeLast([
          ..._messages,
          AssistantMessageEntity(
            role: AssistantMessageRole.assistant,
            content: reply.reply,
            suggestions: reply.suggestions,
          ),
        ]);
        emit(AssistantState.loaded(messages: _messages));
      case FailureResult(failure: final failure):
        emit(
          AssistantState.error(message: failure.message, messages: _messages),
        );
    }
  }

  List<AssistantMessageEntity> _takeLast(
    List<AssistantMessageEntity> messages,
  ) {
    final start = messages.length > maxConversationMessages
        ? messages.length - maxConversationMessages
        : 0;
    return List.unmodifiable(messages.skip(start));
  }
}
