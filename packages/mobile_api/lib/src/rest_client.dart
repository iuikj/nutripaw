import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'rest_client.g.dart';

@RestApi()
abstract class NutriPawRestClient {
  factory NutriPawRestClient(Dio dio, {String baseUrl}) = _NutriPawRestClient;

  @GET('/tasks/{taskId}')
  Future<HttpResponse<dynamic>> getTask(@Path('taskId') String taskId);

  @GET('/auth/me')
  Future<HttpResponse<dynamic>> getMe();

  @PUT('/auth/profile')
  Future<HttpResponse<dynamic>> updateProfile(
    @Body() Map<String, dynamic> data,
  );

  @GET('/pets/')
  Future<HttpResponse<dynamic>> listPets(@Query('is_active') bool isActive);

  @GET('/pets/{petId}')
  Future<HttpResponse<dynamic>> getPet(@Path('petId') String petId);

  @POST('/pets/')
  Future<HttpResponse<dynamic>> createPet(@Body() Map<String, dynamic> data);

  @PUT('/pets/{petId}')
  Future<HttpResponse<dynamic>> updatePet(
    @Path('petId') String petId,
    @Body() Map<String, dynamic> data,
  );

  @DELETE('/pets/{petId}')
  Future<HttpResponse<dynamic>> deletePet(@Path('petId') String petId);

  @GET('/meals/today')
  Future<HttpResponse<dynamic>> getTodayMeals(@Query('pet_id') String petId);

  @GET('/meals/date')
  Future<HttpResponse<dynamic>> getMealsByDate(
    @Query('pet_id') String petId,
    @Query('target_date') String targetDate,
  );

  @POST('/meals/{mealId}/complete')
  Future<HttpResponse<dynamic>> completeMeal(
    @Path('mealId') String mealId,
    @Body() Map<String, dynamic> data,
  );

  @DELETE('/meals/{mealId}/complete')
  Future<HttpResponse<dynamic>> uncompleteMeal(@Path('mealId') String mealId);

  @GET('/calendar/monthly')
  Future<HttpResponse<dynamic>> getMonthlyCalendar(
    @Query('pet_id') String petId,
    @Query('year') int year,
    @Query('month') int month,
  );

  @GET('/todos/')
  Future<HttpResponse<dynamic>> getTodos(
    @Query('date_start') String? dateStart,
    @Query('date_end') String? dateEnd,
    @Query('pet_id') String? petId,
    @Query('is_completed') bool? isCompleted,
  );

  @POST('/todos/')
  Future<HttpResponse<dynamic>> createTodo(@Body() Map<String, dynamic> data);

  @PUT('/todos/{todoId}')
  Future<HttpResponse<dynamic>> updateTodo(
    @Path('todoId') String todoId,
    @Body() Map<String, dynamic> data,
  );

  @DELETE('/todos/{todoId}')
  Future<HttpResponse<dynamic>> deleteTodo(@Path('todoId') String todoId);

  @POST('/todos/{todoId}/complete')
  Future<HttpResponse<dynamic>> completeTodo(@Path('todoId') String todoId);

  @DELETE('/todos/{todoId}/complete')
  Future<HttpResponse<dynamic>> uncompleteTodo(@Path('todoId') String todoId);

  @GET('/plans/')
  Future<HttpResponse<dynamic>> getPlans();

  @GET('/plans/{planId}')
  Future<HttpResponse<dynamic>> getPlan(@Path('planId') String planId);

  @POST('/plans/{planId}/confirm')
  Future<HttpResponse<dynamic>> confirmPlan(@Path('planId') String planId);

  @POST('/plans/{planId}/apply')
  Future<HttpResponse<dynamic>> applyPlan(@Path('planId') String planId);

  @DELETE('/plans/{planId}')
  Future<HttpResponse<dynamic>> deletePlan(@Path('planId') String planId);

  @GET('/ingredients/')
  Future<HttpResponse<dynamic>> getIngredients(
    @Query('keyword') String? keyword,
    @Query('category') String? category,
    @Query('sub_category') String? subCategory,
    @Query('scope') String? scope,
    @Query('limit') int limit,
    @Query('offset') int offset,
  );

  @GET('/ingredients/categories')
  Future<HttpResponse<dynamic>> getIngredientCategories();

  @POST('/ingredients/')
  Future<HttpResponse<dynamic>> createIngredient(
    @Body() Map<String, dynamic> data,
  );

  @PUT('/ingredients/{ingredientId}')
  Future<HttpResponse<dynamic>> updateIngredient(
    @Path('ingredientId') String ingredientId,
    @Body() Map<String, dynamic> data,
  );

  @DELETE('/ingredients/{ingredientId}')
  Future<HttpResponse<dynamic>> deleteIngredient(
    @Path('ingredientId') String ingredientId,
  );

  @POST('/weights/')
  Future<HttpResponse<dynamic>> recordWeight(@Body() Map<String, dynamic> data);

  @GET('/weights/history')
  Future<HttpResponse<dynamic>> getWeightHistory(
    @Query('pet_id') String petId,
    @Query('days') int days,
  );

  @GET('/weights/latest')
  Future<HttpResponse<dynamic>> getLatestWeight(@Query('pet_id') String petId);

  @DELETE('/weights/{recordId}')
  Future<HttpResponse<dynamic>> deleteWeightRecord(
    @Path('recordId') String recordId,
  );
}
