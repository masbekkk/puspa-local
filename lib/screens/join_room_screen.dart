import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:local_flora_app/providers/room_provider.dart';
import 'package:local_flora_app/utils/room_code_generator.dart';
import 'package:uuid/uuid.dart';

/// Join Room Screen
/// 
/// Allows users to join a multiplayer quiz room by code or browse available rooms.
class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  final _roomCodeController = TextEditingController();
  final _usernameController = TextEditingController();
  String? _playerId;

  @override
  void initState() {
    super.initState();
    _playerId = const Uuid().v4();
    _usernameController.text = 'Player${_playerId!.substring(0, 4)}';
  }

  @override
  void dispose() {
    _roomCodeController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _joinRoom() async {
    final roomCode = _roomCodeController.text.trim().toUpperCase().replaceAll('-', '');
    
    if (roomCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a room code')),
      );
      return;
    }

    if (!RoomCodeGenerator.isValid(roomCode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid room code format')),
      );
      return;
    }

    if (_usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username')),
      );
      return;
    }

    final roomNotifier = ref.read(roomProvider.notifier);
    
    await roomNotifier.joinRoom(
      roomId: roomCode,
      playerId: _playerId!,
      username: _usernameController.text.trim(),
    );

    final roomState = ref.read(roomProvider);
    
    if (roomState.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${roomState.error}')),
        );
      }
    } else if (roomState.room != null && mounted) {
      Navigator.pushReplacementNamed(context, Routes.waitingRoom);
    }
  }

  void _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    if (clipboardData?.text != null) {
      setState(() {
        _roomCodeController.text = clipboardData!.text!
            .toUpperCase()
            .replaceAll('-', '')
            .replaceAll(' ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Room'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.group_add,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'Join a Quiz Room',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Username
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Your Username',
                hintText: 'Enter your username',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 24),
            // Room Code
            TextField(
              controller: _roomCodeController,
              decoration: InputDecoration(
                labelText: 'Room Code',
                hintText: 'Enter room code',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.vpn_key),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste),
                  onPressed: _pasteFromClipboard,
                  tooltip: 'Paste from clipboard',
                ),
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                return null;
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the 6-character room code',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            // Join Button
            ElevatedButton(
              onPressed: roomState.isLoading ? null : _joinRoom,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: roomState.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Join Room'),
            ),
            const SizedBox(height: 16),
            // Browse Rooms Button (future feature)
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Room browsing coming soon!'),
                  ),
                );
              },
              icon: const Icon(Icons.search),
              label: const Text('Browse Available Rooms'),
            ),
            if (roomState.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  roomState.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

