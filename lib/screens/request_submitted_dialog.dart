import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';

/// Shown after a new-passport or renewal request is submitted.
Future<void> showRequestSubmittedDialog(
    BuildContext context, PassportRequest request) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Request submitted'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Please pay the fees using this reference number:'),
          const SizedBox(height: 12),
          SelectableText(
            request.reference,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('${request.kind} • ${request.center} • ${request.type}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Clipboard.setData(ClipboardData(text: request.reference)),
          child: const Text('Copy'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
