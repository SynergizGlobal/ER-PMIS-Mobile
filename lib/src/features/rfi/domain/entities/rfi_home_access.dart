/// RFI Home card visibility. Live ER web does not call `/rfi/home-access`;
/// it shows cards from the signed-in role and department.
class RfiHomeAccess {
  const RfiHomeAccess({
    required this.hasValidationPageAccess,
    required this.cardAccess,
  });

  final bool hasValidationPageAccess;
  final Map<String, bool> cardAccess;

  bool allows(String accessKey) => cardAccess[accessKey] == true;

  /// Matches the live ER web Home cards.
  ///
  /// Always shown: Created, Submitted, Approved, Rejected, Closed.
  /// Scheduled and Rescheduled are hidden for `engg` and Data Admin.
  /// Reopened and Validation Pending are not on the ER web dashboard.
  factory RfiHomeAccess.forErWeb({
    required String userRoleNameFk,
    required String departmentFk,
    required bool hasValidationPageAccess,
  }) {
    final bool engineer = departmentFk.trim().toLowerCase() == 'engg';
    final bool dataAdmin = userRoleNameFk.trim().toLowerCase() == 'data admin';
    final bool hideScheduled = engineer || dataAdmin;
    return RfiHomeAccess(
      hasValidationPageAccess: hasValidationPageAccess,
      cardAccess: <String, bool>{
        'RFI_CREATED': true,
        'RFI_REOPENED': false,
        'RFI_SCHEDULED': !hideScheduled,
        'RFI_RESCHEDULED': !hideScheduled,
        'RFI_SUBMITTED': true,
        'VALIDATION_PENDING': false,
        'RFI_APPROVED': true,
        'RFI_REJECTED': true,
        'RFI_CLOSED': true,
      },
    );
  }
}
