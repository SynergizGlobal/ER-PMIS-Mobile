class RfiLogRow {
  const RfiLogRow({
    required this.id,
    required this.status,
    required this.contract,
    required this.structure,
    required this.project,
    required this.rfiCategory,
    required this.rfiDescription,
    required this.rfiId,
    required this.nameOfRepresentative,
    required this.person,
    required this.dateRaised,
    required this.conRespondedDate,
    required this.enggRespondedDate,
    required this.notes,
    required this.txnId,
    required this.validationStatus,
    this.isRfiReOpened = false,
    this.enggApproval = '',
    this.isRfiRequired = '',
  });

  final int? id;
  final String status;
  final String contract;
  final String structure;
  final String project;
  final String rfiCategory;
  final String rfiDescription;
  final String rfiId;
  final String nameOfRepresentative;
  final String person;
  final String dateRaised;
  final String conRespondedDate;
  final String enggRespondedDate;
  final String notes;
  final String txnId;
  final String validationStatus;
  final bool isRfiReOpened;
  final String enggApproval;
  final String isRfiRequired;

  String get statusLabel => rfiLogStatusLabel(
    status,
    validationStatus: validationStatus,
    isRfiReOpened: isRfiReOpened,
  );

  bool get canDownload => rfiId.trim().isNotEmpty && txnId.trim().isNotEmpty;

  factory RfiLogRow.fromJson(Map<String, dynamic> json) {
    return RfiLogRow(
      id: _readId(json['id']),
      status: _text(json['status']),
      contract: _text(json['contract']),
      structure: _text(json['structure']),
      project: _text(json['project']),
      rfiCategory: _text(json['rfiCategory']),
      rfiDescription: _text(json['rfiDescription']),
      rfiId: _text(json['rfiId']),
      nameOfRepresentative: _text(json['nameOfRepresentative']),
      person: _text(json['person']),
      dateRaised: _text(json['dateRaised']),
      conRespondedDate: _text(json['conRespondedDate']),
      enggRespondedDate: _text(json['enggRespondedDate']),
      notes: _text(json['notes']),
      txnId: _firstText(json, const <String>[
        'txnId',
        'txnID',
        'transactionId',
      ]),
      validationStatus: _text(json['validationStatus']),
      isRfiReOpened: _bool(json['isRfiReOpened'] ?? json['isRfiReopened']),
      enggApproval: _firstText(json, const <String>[
        'enggApproval',
        'approvalStatus',
      ]),
      isRfiRequired: _firstText(json, const <String>[
        'isRfiRequired',
        'rfiRequired',
      ]),
    );
  }
}

String rfiLogStatusLabel(
  String status, {
  String? validationStatus,
  bool isRfiReOpened = false,
}) {
  if (isRfiReOpened) {
    return 'REOPENED';
  }
  final String raw = status.trim();
  if (raw.isEmpty) {
    return '—';
  }
  final String upper = raw.toUpperCase();
  final String validation = (validationStatus ?? '').trim().toUpperCase();
  if (upper == 'REOPENED') {
    return 'REOPENED';
  }
  if (upper == 'INSPECTION_DONE' && validation == 'REJECTED') {
    return 'Rejected';
  }
  if (upper == 'INSPECTION_DONE') {
    return 'Closed';
  }
  if (upper == 'CREATED' || upper == 'OPEN') {
    return 'Open';
  }
  if (upper == 'DELETED') {
    return 'Deleted';
  }
  if (upper == 'REJECTED') {
    return 'Rejected';
  }
  if (upper == 'UNDER_CON_RECTIFICATION') {
    return 'Under con. rectification';
  }
  if (upper == 'UNDER_ENGG_RECTIFICATION') {
    return 'Under engg. rectification';
  }
  return raw.replaceAll('_', ' ');
}

bool _bool(Object? value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    final String text = value.trim().toLowerCase();
    return text == 'true' || text == '1' || text == 'yes';
  }
  return false;
}

enum RfiLogRowAction {
  reopen('Reopen RFI'),
  upload('Upload Attachments');

  const RfiLogRowAction(this.menuLabel);

  final String menuLabel;
}

/// Web RFI Log Action menu: Reopen and/or Upload Attachments.
List<RfiLogRowAction> rfiLogRowActions(
  RfiLogRow row, {
  required bool canReopenAccess,
}) {
  final bool inspectionDone =
      row.status.trim().toUpperCase() == 'INSPECTION_DONE';
  final bool accepted = row.enggApproval.trim().toLowerCase() == 'accepted';
  if (!inspectionDone || !accepted) {
    return const <RfiLogRowAction>[];
  }
  final bool workWithoutRfi =
      row.rfiCategory.trim().toUpperCase() == 'WORK' &&
      row.isRfiRequired.trim().toLowerCase() == 'no';
  return <RfiLogRowAction>[
    if (canReopenAccess && !workWithoutRfi) RfiLogRowAction.reopen,
    RfiLogRowAction.upload,
  ];
}

String rfiLogCell(String value) {
  final String text = value.trim();
  if (text.isEmpty) {
    return '—';
  }
  return text;
}

int? _readId(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value.trim());
  }
  return null;
}

String _text(Object? value) {
  if (value == null) {
    return '';
  }
  final String text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') {
    return '';
  }
  return text;
}

String _firstText(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final String text = _text(json[key]);
    if (text.isNotEmpty) {
      return text;
    }
  }
  return '';
}
