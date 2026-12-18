import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

/// Custom azkar data (spec Part 3), persisted locally.
///
/// The read never fails from the caller's point of view (defaults on
/// unreadable data, payload preserved); writes return a [Result].
abstract interface class CustomAzkarRepository {
  Future<CustomAzkarData> read();

  Future<Result<void>> write(CustomAzkarData data);
}
