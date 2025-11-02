import 'dart:math';

/// Room code generator utility
/// 
/// Generates unique, readable room codes for joining multiplayer games.
class RoomCodeGenerator {
  static final Random _random = Random();
  
  // Characters to use (excluding confusing characters like 0, O, I, 1, etc.)
  static const String _chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  
  /// Generate a random room code
  /// 
  /// [length] - Length of the code (default: 6)
  /// Returns a readable room code like "ABC123"
  static String generate({int length = 6}) {
    final buffer = StringBuffer();
    for (int i = 0; i < length; i++) {
      buffer.write(_chars[_random.nextInt(_chars.length)]);
    }
    return buffer.toString();
  }
  
  /// Validate room code format
  /// 
  /// Returns true if code matches expected format
  static bool isValid(String code, {int expectedLength = 6}) {
    if (code.length != expectedLength) return false;
    
    // Check all characters are valid
    for (int i = 0; i < code.length; i++) {
      if (!_chars.contains(code[i].toUpperCase())) {
        return false;
      }
    }
    
    return true;
  }
  
  /// Format room code for display (adds spaces/hyphens)
  /// Example: "ABC123" -> "ABC-123"
  static String format(String code) {
    if (code.length == 6) {
      return '${code.substring(0, 3)}-${code.substring(3)}';
    }
    return code;
  }
}

