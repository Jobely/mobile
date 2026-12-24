import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/legal/data/unconfigured_legal_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';

final Provider<LegalRepository> legalRepositoryProvider =
    Provider<LegalRepository>((Ref ref) => const UnconfiguredLegalRepository());

/// Texte dans la langue affichée.
final FutureProviderFamily<PrivacyPolicy, Locale> privacyPolicyProvider =
    FutureProvider.autoDispose.family<PrivacyPolicy, Locale>(
      (Ref ref, Locale locale) =>
          ref.read(legalRepositoryProvider).loadPrivacyPolicy(locale),
      retry: noRetry,
    );
