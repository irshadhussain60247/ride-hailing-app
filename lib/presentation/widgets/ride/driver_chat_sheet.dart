import 'package:flutter/material.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/driver_entity.dart';

/// Interactive in-app chat modal with quick-reply chips for communicating with the driver.
class DriverChatSheet extends StatefulWidget {
  final DriverEntity driver;

  const DriverChatSheet({super.key, required this.driver});

  static Future<void> show(BuildContext context, DriverEntity driver) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DriverChatSheet(driver: driver),
    );
  }

  @override
  State<DriverChatSheet> createState() => _DriverChatSheetState();
}

class _DriverChatSheetState extends State<DriverChatSheet> {
  final _controller = TextEditingController();
  late final List<_ChatMsg> _messages;

  static const _quickReplies = [
    "I'm at the main entrance",
    'Be right out in 1 min',
    'Please call on arrival',
  ];

  @override
  void initState() {
    super.initState();
    _messages = [
      _ChatMsg(
        text: "Hi! I'm on my way to your pickup spot in my ${widget.driver.vehicleColor} ${widget.driver.vehicleModel}.",
        isRider: false,
      ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _messages.add(_ChatMsg(text: trimmed, isRider: true));
      _controller.clear();
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _messages.add(
          const _ChatMsg(text: 'Got it, thank you!', isRider: false),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + bottomInset),
      child: SizedBox(
        height: 380,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chat with ${widget.driver.name}',
              style: AppTypography.heading(context),
            ),
            AppSizes.gapSm,
            Expanded(
              child: ListView.separated(
                itemCount: _messages.length,
                separatorBuilder: (_, __) => AppSizes.gapSm,
                itemBuilder: (ctx, i) {
                  final msg = _messages[i];
                  return Align(
                    alignment: msg.isRider
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 260),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: msg.isRider
                            ? AppColors.primaryAccent
                            : AppColors.surfaceVariantLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          color: msg.isRider
                              ? Colors.white
                              : AppColors.textPrimaryLight,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            AppSizes.gapSm,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickReplies
                    .map(
                      (q) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(q, style: const TextStyle(fontSize: 12)),
                          onPressed: () => _send(q),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            AppSizes.gapSm,
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Message driver...',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _send,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _send(_controller.text),
                  icon: const Icon(Icons.send_rounded, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMsg {
  final String text;
  final bool isRider;
  const _ChatMsg({required this.text, required this.isRider});
}
