import 'package:flutter/material.dart';

enum AlertType { success, error, warning, info }

class CustomAlertDialog extends StatelessWidget {
  final String title;
  final String content;
  final AlertType type;
  final VoidCallback? onConfirm;
  final String confirmText;
  final bool showCancel;

  const CustomAlertDialog({
    super.key,
    required this.title,
    required this.content,
    this.type = AlertType.info,
    this.onConfirm,
    this.confirmText = 'OK',
    this.showCancel = false,
  });

  Color get _color {
    switch (type) {
      case AlertType.success:
        return Colors.greenAccent;
      case AlertType.error:
        return Colors.orangeAccent;
      case AlertType.warning:
        return Colors.redAccent;
      case AlertType.info:
        return Colors.blueAccent;
    }
  }

  IconData get _icon {
    switch (type) {
      case AlertType.success:
        return Icons.check_circle_outline;
      case AlertType.error:
        return Icons.error_outline;
      case AlertType.warning:
        return Icons.warning_amber_rounded;
      case AlertType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.only(
              left: 20,
              top: 45 + 20,
              right: 20,
              bottom: 20,
            ),
            margin: const EdgeInsets.only(top: 45),
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              color: Theme.of(context).brightness == Brightness.light
              ? const Color(0xFFE8E7EF)
              : const Color(0xFF292A2F),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  offset: Offset(0, 10),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  content,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (showCancel)
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    if (showCancel) const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _color,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        if (onConfirm != null) {
                          onConfirm!();
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Text(confirmText),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            child: CircleAvatar(
              backgroundColor: _color,
              radius: 45,
              child: Icon(_icon, size: 50, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
