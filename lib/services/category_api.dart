import 'package:herhealth/services/api_client.dart';

/// Doctor specializations managed by admins in the admin panel.
class CategoryApi {
  CategoryApi._();

  /// Names of the active categories, alphabetical.
  static Future<List<String>> activeNames() async {
    final res = await ApiClient.dio.get('/api/categories');
    return (res.data as List).map((e) => (e as Map)['name'] as String).toList();
  }
}
