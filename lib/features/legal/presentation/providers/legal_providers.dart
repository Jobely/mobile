import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/legal/data/unconfigured_legal_repository.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';

final Provider<LegalRepository> legalRepositoryProvider =
    Provider<LegalRepository>((Ref ref) => const UnconfiguredLegalRepository());

final FutureProvider<PrivacyPolicy> privacyPolicyProvider =
    FutureProvider.autoDispose<PrivacyPolicy>(
      (Ref ref) => ref.read(legalRepositoryProvider).loadPrivacyPolicy(),
      retry: noRetry,
    );
