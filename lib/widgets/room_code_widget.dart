import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_flora_app/utils/room_code_generator.dart';

/// Room Code Display Widget
/// 
/// Displays room code in a large, readable format with copy functionality.
class RoomCodeWidget extends StatelessWidget {
  final String roomCode;
  final bool showCopyButton;

  const RoomCodeWidget({
    super.key,
    required this.roomCode,
    this.showCopyButton = true,
  });

  Future<void> _copyToClipboard(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Room code copied to clipboard!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedCode = RoomCodeGenerator.format(roomCode);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Room Code',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < formattedCode.length; i++)
                  Container(
                    margin: EdgeInsets.only(
                      right: i < formattedCode.length - 1 ? 8 : 0,
                    ),
                    width: 50,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        formattedCode[i],
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (showCopyButton) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _copyToClipboard(context, roomCode),
                icon: const Icon(Icons.copy),
                label: const Text('Copy Code'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

