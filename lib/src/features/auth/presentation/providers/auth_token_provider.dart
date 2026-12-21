import 'package:flutter_riverpod/flutter_riverpod.dart';

final authTokenProvider = StateProvider<String?>((ref) => null);

/// True while an ER PMIS login session is active (cookie-based; JWT may be empty).
final sessionActiveProvider = StateProvider<bool>((ref) => false);
