part of 'assistant_cubit.dart';

@freezed
class AssistantState with _$AssistantState {
  const factory AssistantState.initial() = _Initial;
  const factory AssistantState.loading({
    required List<AssistantMessageEntity> messages,
  }) = _Loading;
  const factory AssistantState.loaded({
    required List<AssistantMessageEntity> messages,
  }) = _Loaded;
  const factory AssistantState.error({
    required String message,
    required List<AssistantMessageEntity> messages,
  }) = _Error;
}
