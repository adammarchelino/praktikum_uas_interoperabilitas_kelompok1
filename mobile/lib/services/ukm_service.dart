import '../demo_data.dart';
import 'api_client.dart';

class UkmService {
  const UkmService(this._api);
  final ApiClient _api;

  Future<List<Ukm>> list() async {
    final response = apiList(await _api.get('ukm'));
    return response.map((item) => Ukm.fromJson(apiObject(item))).toList();
  }

  Future<Ukm> detail(int id) async {
    final results = await Future.wait([
      _api.get('ukm/$id'),
      _api.get('ukm/$id/divisi'),
    ]);
    final divisions = apiList(
      results[1],
    ).map((item) => apiObject(item)['nama']).whereType<String>().toList();
    return Ukm.fromJson(apiObject(results[0]), divisions: divisions);
  }
}
