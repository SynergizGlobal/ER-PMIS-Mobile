class ApiHosts {
  const ApiHosts._();

  static const String prodBaseUrl =
      'https://pmis-clfprojects-er.org/erpmis/';

  /// QA ER PMIS. The path is the one used for QA; it may not be deployed yet.
  static const String qaBaseUrl =
      'https://pmis-clfprojects-er.org/erpmis_qa/';

  /// Hosted privacy policy (same document as [docs/swr-pmis-privacy-policy.html]).
  static const String privacyPolicyUrl =
      'https://syntrackpro.com/images/swr-pmis-privacy-policy.html';

  /// Project map PDF on the prod host (same URL for QA builds).
  static const String systemMapPdfUrl =
      'https://pmis-clfprojects-er.org/erpmis/er-system-map.pdf';

  static Uri originUriFor(String baseUrl) {
    final Uri parsed = Uri.parse(baseUrl);
    return Uri(
      scheme: parsed.scheme,
      host: parsed.host,
      port: parsed.hasPort ? parsed.port : null,
    );
  }
}
