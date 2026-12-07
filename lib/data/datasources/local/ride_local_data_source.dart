import 'dart:convert';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../models/ride_model.dart';

class RideLocalDataSource {
  final LocalStorageService _storage;
  static const String _historyKey = 'rf_ride_history_v1';

  RideLocalDataSource(this._storage);

  Future<void> saveActiveRide(RideModel ride) async {
    await _storage.saveJson(AppConstants.activeRideKey, ride.toJson());
  }

  RideModel? getActiveRide() {
    final json = _storage.getJson(AppConstants.activeRideKey);
    if (json == null) return null;
    try {
      return RideModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearActiveRide() async {
    await _storage.remove(AppConstants.activeRideKey);
  }

  Future<void> saveRideToHistory(RideModel ride) async {
    final list = getRideHistory();
    final updated = [
      ride,
      ...list.where((item) => item.id != ride.id),
    ].take(20).toList();
    final encoded = updated.map((e) => jsonEncode(e.toJson())).toList();
    await _storage.saveStringList(_historyKey, encoded);
  }

  List<RideModel> getRideHistory() {
    final raw = _storage.getStringList(_historyKey);
    final result = <RideModel>[];
    for (final item in raw) {
      try {
        final map = jsonDecode(item);
        if (map is Map<String, dynamic>) {
          result.add(RideModel.fromJson(map));
        }
      } catch (_) {}
    }
    return result;
  }
}
