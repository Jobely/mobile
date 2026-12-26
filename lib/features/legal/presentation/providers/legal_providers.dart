import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/legal/data/unconfigured_legal_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';

final Provider<LegalRepository> legalRepositoryProvider =
    Provider<LegalRepository>((Ref ref) => const UnconfiguredLegalRepository());

typedef LegalRequest = ({LegalDocument document, Locale locale});

/// Texte dans la langue affichée.
final FutureProviderFamily<LegalText, LegalRequest> legalTextProvider =
    FutureProvider.autoDispose.family<LegalText, LegalRequest>(
      (Ref ref, LegalRequest r) =>
          ref.read(legalRepositoryProvider).load(r.document, r.locale),
      retry: noRetry,
    );
