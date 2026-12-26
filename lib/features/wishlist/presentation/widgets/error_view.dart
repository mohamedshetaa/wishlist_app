import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';

/// The user facing text for each failure kind.
///
/// Keeping the Arabic copy in one function means every screen shows the same
/// wording, and the data layer stays free of UI strings.
String messageForFailure(Failure? failure) {
  if (failure == null) {
    return 'حصل خطأ غير متوقع. حاول تاني.';
  }

  return switch (failure.type) {
    FailureType.network => 'مفيش اتصال بالإنترنت. اتأكد من الشبكة وحاول تاني.',
    FailureType.timeout => 'السيرفر خد وقت طويل ومردش. حاول تاني.',
    FailureType.server => 'السيرفر رجع خطأ. جرّب تاني بعد شوية.',
    FailureType.badResponse => 'الرد اللي رجع من السيرفر مش زي المتوقع. حاول تاني.',
    FailureType.parse => 'مش قادرين نقرا البيانات اللي رجعت. حاول تاني.',
    FailureType.unknown => 'حصل خطأ غير متوقع. حاول تاني.',
  };
}

/// Shown when the request fails: icon, Arabic message and a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.failure, required this.onRetry});

  final Failure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              messageForFailure(failure),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('حاول تاني'),
            ),
          ],
        ),
      ),
    );
  }
}
