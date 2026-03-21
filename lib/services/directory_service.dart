import '../models/directory.dart';
import 'api_client.dart';

class DirectoryService {
  final ApiClient _api;

  DirectoryService(this._api);

  Future<List<EmployeeView>> fetchAllEmployees() async {
    return _fetchAll<EmployeeView>(
      path: '/employees/search',
      fromJson: (json) => EmployeeView.fromJson(json),
    );
  }

  Future<List<DepartmentView>> fetchAllDepartments() async {
    return _fetchAll<DepartmentView>(
      path: '/departments/search',
      fromJson: (json) => DepartmentView.fromJson(json),
    );
  }

  Future<List<T>> _fetchAll<T>({
    required String path,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final List<T> allItems = [];
    int page = 1;
    bool hasNext = true;

    while (hasNext) {
      final body = {
        'pagination': {
          'page': page,
          'page_size': 100,
        },
      };
      final res = await _api.postJson(path, body);
      final json = res.json!;
      final result = json['result'] as Map<String, dynamic>;
      final data = result['data'] as List<dynamic>;
      final meta = result['meta'] as Map<String, dynamic>;

      allItems.addAll(
        data.map((item) => fromJson(item as Map<String, dynamic>)),
      );

      hasNext = meta['has_next'] as bool;
      page++;
    }

    return allItems;
  }
}
