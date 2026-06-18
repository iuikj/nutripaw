import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'rest_client.g.dart';

@RestApi()
abstract class NutriPawRestClient {
  factory NutriPawRestClient(Dio dio, {String baseUrl}) = _NutriPawRestClient;

  @GET('/tasks/{taskId}')
  Future<HttpResponse<dynamic>> getTask(@Path('taskId') String taskId);

  @POST('/plans/{planId}/confirm')
  Future<HttpResponse<dynamic>> confirmPlan(@Path('planId') String planId);
}
