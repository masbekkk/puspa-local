import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:local_flora_app/providers/room_provider.dart';
import 'package:local_flora_app/utils/room_code_generator.dart';
import 'package:uuid/uuid.dart';

/// Create Room Screen
/// 
/// Allows users to create a multiplayer quiz room.
class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNameController = TextEditingController();
  int _maxPlayers = 4;
  int _questionCount = 5;
  bool _timeLimitEnabled = false;
  int _timeLimitPerQuestion = 30;

  String? _hostId;
  String? _hostUsername;

  @override
  void initState() {
    super.initState();
    // Generate host ID
    _hostId = const Uuid().v4();
    // Get or generate username
    _hostUsername = 'Host';
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    if (!_formKey.currentState!.validate()) return;

    final roomNotifier = ref.read(roomProvider.notifier);
    
    await roomNotifier.createRoom(
      roomName: _roomNameController.text.trim(),
      hostId: _hostId!,
      maxPlayers: _maxPlayers,
      questionCount: _questionCount,
      timeLimitPerQuestion: _timeLimitEnabled ? _timeLimitPerQuestion : null,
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

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Room'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create a Quiz Room',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              // Room Name
              TextFormField(
                controller: _roomNameController,
                decoration: const InputDecoration(
                  labelText: 'Room Name',
                  hintText: 'Enter room name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.room),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a room name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Max Players
              Text(
                'Maximum Players: $_maxPlayers',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: _maxPlayers.toDouble(),
                min: 2,
                max: 10,
                divisions: 8,
                label: _maxPlayers.toString(),
                onChanged: (value) {
                  setState(() {
                    _maxPlayers = value.toInt();
                  });
                },
              ),
              const SizedBox(height: 24),
              // Question Count
              Text(
                'Number of Questions: $_questionCount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: _questionCount.toDouble(),
                min: 3,
                max: 20,
                divisions: 17,
                label: _questionCount.toString(),
                onChanged: (value) {
                  setState(() {
                    _questionCount = value.toInt();
                  });
                },
              ),
              const SizedBox(height: 24),
              // Time Limit Toggle
              SwitchListTile(
                title: const Text('Enable Time Limit'),
                subtitle: const Text('Set time limit per question'),
                value: _timeLimitEnabled,
                onChanged: (value) {
                  setState(() {
                    _timeLimitEnabled = value;
                  });
                },
              ),
              // Time Limit Selector
              if (_timeLimitEnabled) ...[
                const SizedBox(height: 16),
                Text(
                  'Time per Question: ${_timeLimitPerQuestion}s',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: _timeLimitPerQuestion.toDouble(),
                  min: 10,
                  max: 120,
                  divisions: 11,
                  label: '${_timeLimitPerQuestion}s',
                  onChanged: (value) {
                    setState(() {
                      _timeLimitPerQuestion = value.toInt();
                    });
                  },
                ),
              ],
              const SizedBox(height: 32),
              // Create Button
              ElevatedButton(
                onPressed: roomState.isLoading ? null : _createRoom,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: roomState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create Room'),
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
      ),
    );
  }
}

