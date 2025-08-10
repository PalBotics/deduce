import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deduce/models/clue_game.dart';

class StorageService {
  static const String _currentGameKey = 'current_game';
  static const String _gameHistoryKey = 'game_history';

  static Future<void> saveCurrentGame(ClueGame game) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentGameKey, jsonEncode(game.toJson()));
  }

  static Future<ClueGame?> getCurrentGame() async {
    final prefs = await SharedPreferences.getInstance();
    final gameJson = prefs.getString(_currentGameKey);
    if (gameJson == null) return null;
    
    try {
      return ClueGame.fromJson(jsonDecode(gameJson));
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearCurrentGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentGameKey);
  }

  static Future<void> saveGameToHistory(ClueGame game) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_gameHistoryKey);
    
    List<Map<String, dynamic>> history = [];
    if (historyJson != null) {
      history = List<Map<String, dynamic>>.from(jsonDecode(historyJson));
    }
    
    history.insert(0, game.toJson());
    
    // Keep only the last 50 games
    if (history.length > 50) {
      history = history.take(50).toList();
    }
    
    await prefs.setString(_gameHistoryKey, jsonEncode(history));
  }

  static Future<List<ClueGame>> getGameHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_gameHistoryKey);
    
    if (historyJson == null) return [];
    
    try {
      final historyList = List<Map<String, dynamic>>.from(jsonDecode(historyJson));
      return historyList.map((gameJson) => ClueGame.fromJson(gameJson)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> deleteGameFromHistory(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString(_gameHistoryKey);
    
    if (historyJson == null) return;
    
    try {
      final historyList = List<Map<String, dynamic>>.from(jsonDecode(historyJson));
      historyList.removeWhere((gameJson) => gameJson['id'] == gameId);
      await prefs.setString(_gameHistoryKey, jsonEncode(historyList));
    } catch (e) {
      // Handle error silently
    }
  }
}