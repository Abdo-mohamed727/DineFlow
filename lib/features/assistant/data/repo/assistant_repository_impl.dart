import 'package:dineflow/core/error/exception.dart';
import 'package:dineflow/core/error/failure.dart';
import 'package:dineflow/core/usecases/result.dart';
import 'package:dineflow/features/assistant/data/data_source/assistant_remote_data_source_interface.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_reply_entity.dart';
import 'package:dineflow/features/assistant/domain/repo/assistant_repository_interface.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AssistantRepositoryInterface)
class AssistantRepositoryImpl implements AssistantRepositoryInterface {
  final AssistantRemoteDataSource _remoteDataSource;

  AssistantRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<AssistantReplyEntity>> sendMessage(
    List<AssistantMessageEntity> messages,
  ) async {
    try {
      final reply = await _remoteDataSource.sendMessage(messages);
      return Success(reply.toEntity());
    } on NotFoundException catch (error) {
      return FailureResult(NotFoundFailure(error.message));
    } on ServerException catch (error) {
      return FailureResult(ServerFailure(error.message));
    } catch (error) {
      return FailureResult(ServerFailure(error.toString()));
    }
  }
}
