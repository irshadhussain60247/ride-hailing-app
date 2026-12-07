import 'package:flutter/material.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/datasources/remote/mock_backend_interceptor.dart';

/// Modal bottom sheet allowing reviewers to toggle simulated failure modes.
class ReliabilityLabSheet extends StatefulWidget {
  final MockBackendInterceptor mockBackend;

  const ReliabilityLabSheet({super.key, required this.mockBackend});

  static Future<void> show(
    BuildContext context,
    MockBackendInterceptor mockBackend,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ReliabilityLabSheet(mockBackend: mockBackend),
    );
  }

  @override
  State<ReliabilityLabSheet> createState() => _ReliabilityLabSheetState();
}

class _ReliabilityLabSheetState extends State<ReliabilityLabSheet> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reliability & Edge-Case Simulator',
            style: AppTypography.heading(context),
          ),
          AppSizes.gapXs,
          Text(
            'Toggle failure modes to verify error handling & recovery.',
            style: AppTypography.desc(context),
          ),
          AppSizes.gapMd,
          SwitchListTile(
            title: const Text('Simulate Network Offline'),
            subtitle: const Text('Forces Dio connectionError'),
            value: widget.mockBackend.simulateOffline,
            onChanged: (v) {
              setState(() => widget.mockBackend.simulateOffline = v);
            },
          ),
          SwitchListTile(
            title: const Text('Simulate Server Timeout'),
            subtitle: const Text('Triggers exponential-backoff retry'),
            value: widget.mockBackend.simulateServerTimeout,
            onChanged: (v) {
              setState(() => widget.mockBackend.simulateServerTimeout = v);
            },
          ),
          SwitchListTile(
            title: const Text('Simulate Unexpected API Schema'),
            subtitle: const Text('Tests defensive JSON parser'),
            value: widget.mockBackend.simulateUnexpectedResponse,
            onChanged: (v) {
              setState(() => widget.mockBackend.simulateUnexpectedResponse = v);
            },
          ),
        ],
      ),
    );
  }
}
