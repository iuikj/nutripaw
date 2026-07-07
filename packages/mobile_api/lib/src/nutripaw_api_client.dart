import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

import 'api_envelope.dart';
import 'main_tab_models.dart';
import 'models/task_status_dto.dart';
import 'rest_client.dart';

class NutriPawApiClient {
  const NutriPawApiClient(this._restClient, {this.streamingDio});

  final NutriPawRestClient _restClient;
  final Dio? streamingDio;

  Stream<Map<String, dynamic>> createPlanStream(
    Map<String, dynamic> data, {
    CancelToken? cancelToken,
  }) {
    return _openSseStream(
      '/plans/stream',
      method: 'POST',
      data: data,
      cancelToken: cancelToken,
    );
  }

  Stream<Map<String, dynamic>> resumePlanStream(
    String taskId, {
    CancelToken? cancelToken,
  }) {
    return _openSseStream(
      '/plans/stream',
      queryParameters: {'task_id': taskId},
      cancelToken: cancelToken,
    );
  }

  Future<TaskStatusDto> getTask(String taskId) async {
    final envelope = ApiEnvelope.fromJson<TaskStatusDto>(
      _readEnvelope(await _restClient.getTask(taskId)),
      (value) => TaskStatusDto.fromJson(value as Map<String, dynamic>),
    );
    return _requireData(envelope);
  }

  Future<dynamic> getTaskResult(String taskId) async {
    final dio = _requireDio();
    final response = await dio.get<dynamic>('/tasks/$taskId/result');
    final envelope = ApiEnvelope.fromJson<dynamic>(
      _readEnvelope(response),
      (value) => value,
    );
    if (!envelope.isSuccess) {
      throw ApiEnvelopeException(envelope.message, code: envelope.code);
    }
    return envelope.data;
  }

  Future<void> cancelTask(String taskId) async {
    final dio = _requireDio();
    final response = await dio.delete<dynamic>('/tasks/$taskId');
    final envelope = ApiEnvelope.fromJson<dynamic>(
      _readEnvelope(response),
      (value) => value,
    );
    if (!envelope.isSuccess) {
      throw ApiEnvelopeException(envelope.message, code: envelope.code);
    }
  }

  Future<AppUser> getMe() async {
    return _dataFromResponse<AppUser>(
      await _restClient.getMe(),
      (value) => AppUser.fromJson(_asMap(value)),
    );
  }

  Future<AppUser> updateProfile(ProfileDraft draft) async {
    return _dataFromResponse<AppUser>(
      await _restClient.updateProfile(draft.toJson()),
      (value) => AppUser.fromJson(_asMap(value)),
    );
  }

  Future<String> uploadUserAvatar(AvatarUploadFile file) {
    return _uploadAvatar('/auth/avatar', file);
  }

  Future<List<Pet>> listPets({bool isActive = true}) async {
    final data = await _mapData(await _restClient.listPets(isActive));
    return _items(data).map(Pet.fromJson).toList();
  }

  Future<Pet> getPet(String petId) async {
    return _dataFromResponse<Pet>(
      await _restClient.getPet(petId),
      (value) => Pet.fromJson(_asMap(value)),
    );
  }

  Future<Pet> createPet(PetDraft draft) async {
    return _dataFromResponse<Pet>(
      await _restClient.createPet(draft.toJson()),
      (value) => Pet.fromJson(_asMap(value)),
    );
  }

  Future<Pet> updatePet(String petId, PetDraft draft) async {
    return _dataFromResponse<Pet>(
      await _restClient.updatePet(petId, draft.toJson(partial: true)),
      (value) => Pet.fromJson(_asMap(value)),
    );
  }

  Future<String> uploadPetAvatar(String petId, AvatarUploadFile file) {
    return _uploadAvatar('/pets/${Uri.encodeComponent(petId)}/avatar', file);
  }

  Future<void> deletePet(String petId) async {
    await _mapData(await _restClient.deletePet(petId));
  }

  Future<TodayMeals> getTodayMeals(String petId) async {
    return _dataFromResponse<TodayMeals>(
      await _restClient.getTodayMeals(petId),
      (value) => TodayMeals.fromJson(_asMap(value)),
    );
  }

  Future<TodayMeals> getMealsByDate(String petId, String targetDate) async {
    return _dataFromResponse<TodayMeals>(
      await _restClient.getMealsByDate(petId, targetDate),
      (value) => TodayMeals.fromJson(_asMap(value)),
    );
  }

  Future<void> completeMeal(String mealId, {String? notes}) async {
    await _mapData(
      await _restClient.completeMeal(mealId, {
        if (notes?.isNotEmpty == true) 'notes': notes,
      }),
    );
  }

  Future<void> uncompleteMeal(String mealId) async {
    await _mapData(await _restClient.uncompleteMeal(mealId));
  }

  Future<MonthlyCalendar> getMonthlyCalendar(
    String petId, {
    required int year,
    required int month,
  }) async {
    return _dataFromResponse<MonthlyCalendar>(
      await _restClient.getMonthlyCalendar(petId, year, month),
      (value) => MonthlyCalendar.fromJson(_asMap(value)),
    );
  }

  Future<List<TodoItem>> getTodos({
    String? dateStart,
    String? dateEnd,
    String? petId,
    bool? isCompleted,
  }) async {
    final data = await _mapData(
      await _restClient.getTodos(dateStart, dateEnd, petId, isCompleted),
    );
    return _items(data).map(TodoItem.fromJson).toList();
  }

  Future<TodoItem> createTodo(TodoDraft draft) async {
    return _dataFromResponse<TodoItem>(
      await _restClient.createTodo(draft.toJson()),
      (value) => TodoItem.fromJson(_asMap(value)),
    );
  }

  Future<TodoItem> updateTodo(String todoId, TodoDraft draft) async {
    return _dataFromResponse<TodoItem>(
      await _restClient.updateTodo(todoId, draft.toJson()),
      (value) => TodoItem.fromJson(_asMap(value)),
    );
  }

  Future<void> deleteTodo(String todoId) async {
    await _mapData(await _restClient.deleteTodo(todoId));
  }

  Future<void> completeTodo(String todoId) async {
    await _mapData(await _restClient.completeTodo(todoId));
  }

  Future<void> uncompleteTodo(String todoId) async {
    await _mapData(await _restClient.uncompleteTodo(todoId));
  }

  Future<List<DietPlanSummary>> getPlans() async {
    final data = await _mapData(await _restClient.getPlans());
    return _items(data).map(DietPlanSummary.fromJson).toList();
  }

  Future<DietPlanDetail> getPlan(String planId) async {
    return _dataFromResponse<DietPlanDetail>(
      await _restClient.getPlan(planId),
      (value) => DietPlanDetail.fromJson(_asMap(value)),
    );
  }

  Future<String> confirmPlan(String planId) async {
    final envelope = ApiEnvelope.fromJson<Map<String, dynamic>>(
      _readEnvelope(await _restClient.confirmPlan(planId)),
      (value) => value as Map<String, dynamic>,
    );
    final data = _requireData(envelope);
    return data['plan_id'] as String? ?? planId;
  }

  Future<ApplyPlanResult> applyPlan(String planId) async {
    return _dataFromResponse<ApplyPlanResult>(
      await _restClient.applyPlan(planId),
      (value) => ApplyPlanResult.fromJson(_asMap(value)),
    );
  }

  Future<void> deletePlan(String planId) async {
    await _mapData(await _restClient.deletePlan(planId));
  }

  Future<List<Ingredient>> getIngredients({
    String? keyword,
    String? category,
    String? subCategory,
    String? scope,
    int limit = 50,
    int offset = 0,
  }) async {
    final page = await getIngredientPage(
      keyword: keyword,
      category: category,
      subCategory: subCategory,
      scope: scope,
      limit: limit,
      offset: offset,
    );
    return page.items;
  }

  Future<IngredientPage> getIngredientPage({
    String? keyword,
    String? category,
    String? subCategory,
    String? scope,
    int limit = 50,
    int offset = 0,
  }) async {
    final data = await _mapData(
      await _restClient.getIngredients(
        keyword,
        category,
        subCategory,
        scope,
        limit,
        offset,
      ),
    );
    return IngredientPage.fromJson(data);
  }

  Future<List<String>> getIngredientCategories() async {
    final items = await getIngredientCategoryItems();
    return items
        .map((item) => item.category)
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();
  }

  Future<List<IngredientCategoryItem>> getIngredientCategoryItems() async {
    final data = await _requireAnyData(
      await _restClient.getIngredientCategories(),
    );
    if (data is List) {
      return data
          .map(_asMap)
          .map(IngredientCategoryItem.fromJson)
          .where((item) => item.category.isNotEmpty)
          .toList();
    }
    return const [];
  }

  Future<Ingredient> createIngredient(IngredientDraft draft) async {
    return _dataFromResponse<Ingredient>(
      await _restClient.createIngredient(draft.toJson()),
      (value) => Ingredient.fromJson(_asMap(value)),
    );
  }

  Future<Ingredient> updateIngredient(
    String ingredientId,
    IngredientDraft draft,
  ) async {
    return _dataFromResponse<Ingredient>(
      await _restClient.updateIngredient(ingredientId, draft.toJson()),
      (value) => Ingredient.fromJson(_asMap(value)),
    );
  }

  Future<void> deleteIngredient(String ingredientId) async {
    await _mapData(await _restClient.deleteIngredient(ingredientId));
  }

  Future<WeightRecord> recordWeight({
    required String petId,
    required double weight,
    String? recordedDate,
    String? notes,
  }) async {
    return _dataFromResponse<WeightRecord>(
      await _restClient.recordWeight({
        'pet_id': petId,
        'weight': weight,
        if (recordedDate?.isNotEmpty == true) 'recorded_date': recordedDate,
        if (notes?.isNotEmpty == true) 'notes': notes,
      }),
      (value) => WeightRecord.fromJson(_asMap(value)),
    );
  }

  Future<List<WeightRecord>> getWeightHistory(
    String petId, {
    int days = 30,
  }) async {
    final data = await _requireAnyData(
      await _restClient.getWeightHistory(petId, days),
    );
    if (data is List) {
      return data.map(_asMap).map(WeightRecord.fromJson).toList();
    }
    return const [];
  }

  Future<WeightRecord?> getLatestWeight(String petId) async {
    final data = await _requireAnyData(
      await _restClient.getLatestWeight(petId),
    );
    if (data == null) {
      return null;
    }
    return WeightRecord.fromJson(_asMap(data));
  }

  Future<void> deleteWeightRecord(String recordId) async {
    await _mapData(await _restClient.deleteWeightRecord(recordId));
  }

  Future<String> _uploadAvatar(String path, AvatarUploadFile file) async {
    final contentType = file.resolvedContentType;
    if (contentType == null) {
      throw const ApiEnvelopeException(
        'Avatar must be a JPEG, PNG, or WebP image',
      );
    }
    final response = await _requireDio().post<dynamic>(
      path,
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.fileName,
          contentType: MediaType.parse(contentType),
        ),
      }),
    );
    final data = _asMap(await _requireAnyData(response));
    final avatarUrl = data['avatar_url']?.toString();
    if (avatarUrl == null || avatarUrl.isEmpty) {
      throw const ApiEnvelopeException('Avatar response is missing avatar_url');
    }
    return avatarUrl;
  }

  Future<T> _dataFromResponse<T>(
    dynamic response,
    T Function(dynamic value) convert,
  ) async {
    final envelope = ApiEnvelope.fromJson<T>(_readEnvelope(response), convert);
    return _requireData(envelope);
  }

  Future<Map<String, dynamic>> _mapData(dynamic response) async {
    final data = await _requireAnyData(response);
    return _asMap(data);
  }

  Future<dynamic> _requireAnyData(dynamic response) async {
    final envelope = ApiEnvelope.fromJson<dynamic>(
      _readEnvelope(response),
      (value) => value,
    );
    if (!envelope.isSuccess) {
      throw ApiEnvelopeException(envelope.message, code: envelope.code);
    }
    return envelope.data;
  }

  T _requireData<T>(ApiEnvelope<T> envelope) {
    if (!envelope.isSuccess) {
      throw ApiEnvelopeException(envelope.message, code: envelope.code);
    }

    final data = envelope.data;
    if (data == null) {
      throw ApiEnvelopeException('Response data is empty', code: envelope.code);
    }

    return data;
  }

  List<Map<String, dynamic>> _items(Map<String, dynamic> data) {
    final rawItems = data['items'];
    if (rawItems is! List) {
      return const [];
    }
    return rawItems.map(_asMap).toList();
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return const {};
  }

  Map<String, dynamic> _readEnvelope(dynamic response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const ApiEnvelopeException('Response is not a JSON object');
  }

  Dio _requireDio() {
    final dio = streamingDio;
    if (dio == null) {
      throw const ApiEnvelopeException(
        'Streaming requires a Dio-backed client',
      );
    }
    return dio;
  }

  Stream<Map<String, dynamic>> _openSseStream(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    CancelToken? cancelToken,
  }) async* {
    final dio = _requireDio();
    final response = await dio.request<ResponseBody>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: Options(
        method: method,
        responseType: ResponseType.stream,
        headers: const {'Accept': 'text/event-stream'},
      ),
    );

    final body = response.data;
    if (body == null) {
      throw const ApiEnvelopeException('No stream body returned');
    }

    var buffer = '';
    await for (final chunk in body.stream) {
      buffer += utf8.decode(chunk, allowMalformed: true);
      final lines = buffer.split('\n');
      buffer = lines.removeLast();
      for (final line in lines) {
        final trimmed = line.trimRight();
        if (!trimmed.startsWith('data: ')) {
          continue;
        }
        final payload = trimmed.substring(6).trim();
        if (payload.isEmpty || payload == '[DONE]') {
          continue;
        }
        final decoded = jsonDecode(payload);
        if (decoded is Map<String, dynamic>) {
          yield decoded;
        } else if (decoded is Map) {
          yield decoded.map((key, value) => MapEntry(key.toString(), value));
        }
      }
    }
  }
}
