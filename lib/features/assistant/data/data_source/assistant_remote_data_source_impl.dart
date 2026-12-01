import 'package:dineflow/core/error/exception.dart';
import 'package:dineflow/core/networking/api_constants.dart';
import 'package:dineflow/core/networking/api_error_handler.dart';
import 'package:dineflow/features/assistant/data/data_source/assistant_remote_data_source_interface.dart';
import 'package:dineflow/features/assistant/data/models/assistant_reply_model.dart';
import 'package:dineflow/features/assistant/domain/entity/assistant_message_entity.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AssistantRemoteDataSource)
class AssistantRemoteDataSourceImpl implements AssistantRemoteDataSource {
  final Dio _dio;

  AssistantRemoteDataSourceImpl(this._dio);

  @override
  Future<AssistantReplyModel> sendMessage(
    List<AssistantMessageEntity> messages,
  ) async {
    try {
      final response = await _dio.post(
        ApiConstants.assistant,
        data: {
          'messages': messages
              .map(
                (message) => {
                  'role': message.role.name,
                  'content': message.content,
                },
              )
              .toList(growable: false),
        },
      );
      final statusCode = response.statusCode;
      if (statusCode != null && (statusCode < 200 || statusCode >= 300)) {
        ApiErrorHandler.throwAppException(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
          ),
          fallback: 'Could not get a reply from the assistant.',
        );
      }

      final envelope = response.data;
      if (envelope is! Map) {
        throw const ServerException('Unexpected assistant response.');
      }
      final responseEnvelope = Map<String, dynamic>.from(envelope);
      if (responseEnvelope['success'] == false) {
        final message =
            responseEnvelope['message'] ?? responseEnvelope['error'];
        throw ServerException(
          message is String && message.isNotEmpty
              ? message
              : 'Could not get a reply from the assistant.',
          statusCode: statusCode,
        );
      }

      final data = responseEnvelope['data'];
      if (data is! Map) {
        throw const ServerException('Unexpected assistant response.');
      }
      return AssistantReplyModel.fromJson(Map<String, dynamic>.from(data));
    } on AppException {
      rethrow;
    } catch (error) {
      ApiErrorHandler.throwAppException(
        error,
        fallback: 'Could not get a reply from the assistant.',
      );
    }
  }
}
