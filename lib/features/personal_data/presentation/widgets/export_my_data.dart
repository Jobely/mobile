import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/features/authentication/presentation/widgets/protected_document.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';

/// Toutes ses données, paies comprises : le mot de passe est demandé à chaque
/// fois.
Future<void> exportMyData(BuildContext context, WidgetRef ref) =>
    shareProtectedDocument(
      context,
      ref,
      ref.read(personalDataRepositoryProvider).export,
      alwaysAskPassword: true,
    );
