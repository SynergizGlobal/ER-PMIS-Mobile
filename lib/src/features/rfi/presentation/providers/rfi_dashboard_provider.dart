import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:er_pmis_mobile/src/features/auth/domain/entities/auth_session.dart';
import 'package:er_pmis_mobile/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:er_pmis_mobile/src/features/rfi/data/datasources/rfi_dashboard_remote_data_source.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_dashboard_snapshot.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/entities/rfi_home_access.dart';
import 'package:er_pmis_mobile/src/features/rfi/domain/rfi_user_role.dart';

final rfiDashboardProvider = FutureProvider.autoDispose<RfiDashboardSnapshot>((
  ref,
) {
  final AuthSession? session = ref.watch(authControllerProvider).valueOrNull;
  final RfiUserRole role = RfiUserRoleResolver.fromSession(session);
  return ref
      .watch(rfiDashboardRemoteDataSourceProvider)
      .fetchDashboard(
        access: RfiHomeAccess.forErWeb(
          userRoleNameFk: session?.userRoleNameFk ?? '',
          departmentFk: session?.departmentFk ?? '',
          hasValidationPageAccess: role.canViewValidation,
        ),
      );
});
