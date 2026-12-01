import 'package:dineflow/core/error/exception.dart';
import 'package:dineflow/features/assistant/data/data_source/assistant_remote_data_source_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'parses assistant reply and suggestions from the data envelope',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'success': true,
                  'data': {
                    'reply': 'Try this dish.',
                    'suggestions': [
                      {
                        'productId': 'dish-1',
                        'name': 'Soup',
                        'price': 12.5,
                        'quantity': 2,
                      },
                    ],
                  },
                },
              ),
            );
          },
        ),
      );

      final reply = await AssistantRemoteDataSourceImpl(dio).sendMessage([]);

      expect(reply.reply, 'Try this dish.');
      expect(reply.suggestions.single.productId, 'dish-1');
      expect(reply.suggestions.single.quantity, 2);
    },
  );

  test('throws the server message for an error envelope', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              data: {'success': false, 'message': 'Assistant is unavailable.'},
            ),
          );
        },
      ),
    );

    await expectLater(
      AssistantRemoteDataSourceImpl(dio).sendMessage([]),
      throwsA(
        isA<ServerException>().having(
          (exception) => exception.message,
          'message',
          'Assistant is unavailable.',
        ),
      ),
    );
  });

  test('throws the server message for a non-2xx response', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 503,
              data: {'success': false, 'message': 'Assistant service is down.'},
            ),
          );
        },
      ),
    );

    await expectLater(
      AssistantRemoteDataSourceImpl(dio).sendMessage([]),
      throwsA(
        isA<ServerException>().having(
          (exception) => exception.message,
          'message',
          'Assistant service is down.',
        ),
      ),
    );
  });
}
