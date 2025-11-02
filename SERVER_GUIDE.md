# Socket.IO Server Guide for Multiplayer Quiz

This guide explains how to set up a Socket.IO server for the Local Flora Learning App multiplayer functionality.

## Overview

The multiplayer feature requires a Socket.IO server to handle:
- Room creation and management
- Player join/leave events
- Real-time quiz synchronization
- Score updates and leaderboard

## Quick Start

### Option 1: Node.js Server (Recommended)

#### 1. Install Dependencies

```bash
mkdir flora-quiz-server
cd flora-quiz-server
npm init -y
npm install socket.io express cors
```

#### 2. Create Server File (`server.js`)

```javascript
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');

const app = express();
app.use(cors());

const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

// In-memory room storage (use database in production)
const rooms = new Map();

// Room management
io.on('connection', (socket) => {
  console.log('Client connected:', socket.id);

  // Create room
  socket.on('createRoom', (data, ack) => {
    const roomId = generateRoomCode();
    const room = {
      roomId,
      roomName: data.roomName,
      hostId: data.hostId,
      maxPlayers: data.maxPlayers,
      questionCount: data.questionCount,
      timeLimitPerQuestion: data.timeLimitPerQuestion,
      players: [{
        playerId: data.hostId,
        username: data.hostId, // Use actual username
        score: 0,
        accuracy: 0,
        answers: {},
        joinedAt: new Date().toISOString()
      }],
      questions: [],
      status: 'waiting',
      createdAt: new Date().toISOString()
    };

    rooms.set(roomId, room);
    socket.join(roomId);
    
    console.log(`Room created: ${roomId}`);
    ack({ success: true, roomId });
    
    // Send room update to host
    io.to(roomId).emit('roomUpdate', room);
  });

  // Join room
  socket.on('joinRoom', (data, ack) => {
    const room = rooms.get(data.roomId);
    
    if (!room) {
      ack({ success: false, error: 'Room not found' });
      return;
    }

    if (room.players.length >= room.maxPlayers) {
      ack({ success: false, error: 'Room is full' });
      return;
    }

    // Check if username already exists
    if (room.players.some(p => p.username === data.username)) {
      ack({ success: false, error: 'Username already taken' });
      return;
    }

    const newPlayer = {
      playerId: data.playerId,
      username: data.username,
      score: 0,
      accuracy: 0,
      answers: {},
      joinedAt: new Date().toISOString()
    };

    room.players.push(newPlayer);
    socket.join(data.roomId);
    
    console.log(`Player ${data.username} joined room ${data.roomId}`);
    ack({ success: true });
    
    // Broadcast player joined
    socket.to(data.roomId).emit('playerJoined', newPlayer);
    io.to(data.roomId).emit('roomUpdate', room);
  });

  // Leave room
  socket.on('leaveRoom', (data) => {
    const room = rooms.get(data.roomId);
    if (room) {
      room.players = room.players.filter(p => p.playerId !== socket.id);
      socket.leave(data.roomId);
      socket.to(data.roomId).emit('playerLeft', { playerId: socket.id });
      
      if (room.players.length === 0) {
        rooms.delete(data.roomId);
        console.log(`Room ${data.roomId} deleted (empty)`);
      } else {
        io.to(data.roomId).emit('roomUpdate', room);
      }
    }
  });

  // Start quiz (host only)
  socket.on('startQuiz', (data) => {
    const room = rooms.get(data.roomId);
    if (room && room.hostId === socket.id) {
      room.status = 'inProgress';
      io.to(data.roomId).emit('quizStart', {
        roomId: data.roomId,
        questions: room.questions // Send questions
      });
      io.to(data.roomId).emit('roomUpdate', room);
    }
  });

  // Question start (host only)
  socket.on('questionStart', (data) => {
    socket.to(data.roomId).emit('questionStart', data);
  });

  // Answer submission
  socket.on('answerSubmit', (data) => {
    const room = rooms.get(data.roomId);
    if (room) {
      // Process answer and update player score
      // This logic should validate answers and calculate scores
      socket.to(room.hostId).emit('playerAnswer', {
        playerId: socket.id,
        questionId: data.questionId,
        answers: data.answers
      });
    }
  });

  // Score update (host broadcasts)
  socket.on('scoreUpdate', (data) => {
    socket.to(data.roomId).emit('scoreUpdate', data);
  });

  // Quiz complete
  socket.on('quizComplete', (data) => {
    const room = rooms.get(data.roomId);
    if (room) {
      room.status = 'completed';
      io.to(data.roomId).emit('quizComplete', data);
      io.to(data.roomId).emit('roomUpdate', room);
    }
  });

  // Disconnect
  socket.on('disconnect', () => {
    console.log('Client disconnected:', socket.id);
    // Handle player leaving all rooms
    rooms.forEach((room, roomId) => {
      if (room.players.some(p => p.playerId === socket.id)) {
        room.players = room.players.filter(p => p.playerId !== socket.id);
        socket.to(roomId).emit('playerLeft', { playerId: socket.id });
        if (room.players.length === 0) {
          rooms.delete(roomId);
        } else {
          io.to(roomId).emit('roomUpdate', room);
        }
      }
    });
  });
});

// Generate room code
function generateRoomCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let code = '';
  for (let i = 0; i < 6; i++) {
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return code;
}

const PORT = process.env.PORT || 3000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`Socket.IO server running on port ${PORT}`);
  console.log(`Connect your Flutter app to: http://YOUR_IP:${PORT}`);
});
```

#### 3. Create `package.json`

```json
{
  "name": "flora-quiz-server",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "socket.io": "^4.6.0",
    "cors": "^2.8.5"
  },
  "devDependencies": {
    "nodemon": "^2.0.22"
  }
}
```

#### 4. Run Server

```bash
# Development
npm run dev

# Production
npm start
```

### Option 2: Python Server (Alternative)

#### 1. Install Dependencies

```bash
pip install python-socketio flask flask-cors
```

#### 2. Create Server File (`server.py`)

```python
from flask import Flask
from flask_cors import CORS
import socketio
import string
import random

app = Flask(__name__)
CORS(app)

sio = socketio.Server(cors_allowed_origins="*")
app.wsgi_app = socketio.WSGIApp(sio, app.wsgi_app)

# In-memory room storage
rooms = {}

def generate_room_code():
    chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    return ''.join(random.choice(chars) for _ in range(6))

@sio.event
def connect(sid, environ):
    print(f'Client connected: {sid}')

@sio.event
def disconnect(sid):
    print(f'Client disconnected: {sid}')
    # Clean up rooms when players disconnect
    for room_id, room in list(rooms.items()):
        room['players'] = [p for p in room['players'] if p['playerId'] != sid]
        if len(room['players']) == 0:
            del rooms[room_id]
        else:
            sio.emit('roomUpdate', room, room=room_id)

@sio.event
def createRoom(sid, data):
    room_id = generate_room_code()
    room = {
        'roomId': room_id,
        'roomName': data['roomName'],
        'hostId': data['hostId'],
        'maxPlayers': data['maxPlayers'],
        'questionCount': data['questionCount'],
        'timeLimitPerQuestion': data.get('timeLimitPerQuestion'),
        'players': [{
            'playerId': data['hostId'],
            'username': data['hostId'],
            'score': 0,
            'accuracy': 0,
            'answers': {},
            'joinedAt': '2024-01-01T00:00:00Z'
        }],
        'questions': [],
        'status': 'waiting',
        'createdAt': '2024-01-01T00:00:00Z'
    }
    rooms[room_id] = room
    sio.enter_room(sid, room_id)
    sio.emit('roomUpdate', room, room=room_id)
    return {'success': True, 'roomId': room_id}

@sio.event
def joinRoom(sid, data):
    room = rooms.get(data['roomId'])
    if not room:
        return {'success': False, 'error': 'Room not found'}
    
    if len(room['players']) >= room['maxPlayers']:
        return {'success': False, 'error': 'Room is full'}
    
    new_player = {
        'playerId': data['playerId'],
        'username': data['username'],
        'score': 0,
        'accuracy': 0,
        'answers': {},
        'joinedAt': '2024-01-01T00:00:00Z'
    }
    
    room['players'].append(new_player)
    sio.enter_room(sid, data['roomId'])
    sio.emit('playerJoined', new_player, room=data['roomId'])
    sio.emit('roomUpdate', room, room=data['roomId'])
    
    return {'success': True}

if __name__ == '__main__':
    import eventlet
    eventlet.wsgi.server(eventlet.listen(('0.0.0.0', 3000)), app)
```

## Configuration

### Update Flutter App Network Service

Update the server URL in your Flutter app:

```dart
// In lib/services/network_service.dart
// For local development, use your computer's local IP
final serverUrl = 'http://192.168.1.XXX:3000'; // Replace with your IP

// Or for production
final serverUrl = 'http://your-server-domain.com:3000';
```

### Getting Your Local IP Address

**Windows:**
```bash
ipconfig
# Look for IPv4 Address
```

**macOS/Linux:**
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
# Or
hostname -I
```

## Testing

1. Start the server
2. Update the Flutter app with your server IP
3. Test room creation from one device
4. Test joining from another device on the same network

## Deployment

### Local Network Testing
- All devices must be on the same Wi-Fi network
- Use your computer's local IP address
- Make sure firewall allows connections on port 3000

### Production Deployment
- Deploy to cloud service (Heroku, AWS, DigitalOcean, etc.)
- Use HTTPS in production
- Update CORS settings for security
- Use a database instead of in-memory storage

## Message Protocol

See `lib/services/network_service.dart` for the complete message protocol used by the Flutter app.

## Troubleshooting

1. **Connection refused**: Check firewall settings
2. **CORS errors**: Ensure CORS is properly configured
3. **Room not found**: Verify room IDs match between client and server
4. **Port in use**: Change PORT in server code

## Next Steps

- Add database persistence (MongoDB, PostgreSQL, etc.)
- Add authentication
- Add rate limiting
- Add error logging
- Add room persistence

