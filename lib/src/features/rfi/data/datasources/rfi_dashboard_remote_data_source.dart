import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:er_pmis_mobile/src/core/constants/api_constants.dart';
import 'package:er_pmis_mobile/src/core/network/dio_client.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_dashboard_counts.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_dashboard_snapshot.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_home_access.dart';

final rfiDashboardRemoteDataSourceProvider =
    Provider<RfiDashboardRemoteDataSource>((ref) {
      return RfiDashboardRemoteDataSource(ref.watch(dioProvider));
    });

class RfiDashboardRemoteDataSource {
  RfiDashboardRemoteDataSource(this._dio);

  final Dio _dio;

  /// Count failures degrade to zeros. Card visibility comes from [access],
  /// matching the live ER web Home (no `/rfi/home-access` on this host).
  Future<RfiDashboardSnapshot> fetchDashboard({
    required RfiHomeAccess access,
  }) async {
    Object? inspectionCount;
    Object? statusCounts;
    try {
      final Response<dynamic> created = await _dio.get<dynamic>(
        ApiConstants.rfiInspectionCountPath,
      );
      inspectionCount = created.data;
    } on Object {
      inspectionCount = 0;
    }
    try {
      final Response<dynamic> status = await _dio.get<dynamic>(
        ApiConstants.rfiStatusCountsPath,
      );
      statusCounts = status.data;
    } on Object {
      statusCounts = const <String, dynamic>{};
    }

    return RfiDashboardSnapshot(
      access: access,
      counts: RfiDashboardCounts.fromResponses(
        inspectionCount: inspectionCount,
        statusCounts: statusCounts,
      ),
    );
  }
}
