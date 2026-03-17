import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/player.dart';

class SafePlayerData {
  final List<Player> players;
  final double totalBalance;
  final bool hasError;
  final String? errorMessage;

  SafePlayerData({
    required this.players,
    required this.totalBalance,
    this.hasError = false,
    this.errorMessage,
  });

  factory SafePlayerData.fromSnapshot(QuerySnapshot snapshot) {
    try {
      debugPrint('📋 SAFE PLAYER DATA: Processing ${snapshot.docs.length} documents');
      
      final players = snapshot.docs.map((doc) {
        try {
          return Player.fromFirestore(doc);
        } catch (e) {
          debugPrint('📋 SAFE PLAYER DATA: Error parsing player ${doc.id}: $e');
          // Return a safe fallback player
          return Player(
            id: doc.id,
            name: 'Unknown Player',
            phoneNumber: '',
            balance: 0.0,
          );
        }
      }).where((player) => player.id.isNotEmpty).toList();

      // Safe sorting
      players.sort((a, b) {
        final nameA = a.name.trim().toLowerCase();
        final nameB = b.name.trim().toLowerCase();
        return nameA.compareTo(nameB);
      });

      final totalBalance = players.fold<double>(0.0, (sum, player) {
        try {
          return sum + (player.balance.isNaN ? 0.0 : player.balance);
        } catch (e) {
          debugPrint('📋 SAFE PLAYER DATA: Error calculating balance: $e');
          return sum;
        }
      });

      debugPrint('📋 SAFE PLAYER DATA: Successfully processed ${players.length} players');
      debugPrint('💰 SAFE PLAYER DATA: Total balance: $totalBalance');

      return SafePlayerData(
        players: players,
        totalBalance: totalBalance,
        hasError: false,
      );
    } catch (e) {
      debugPrint('📋 SAFE PLAYER DATA: Critical error: $e');
      return SafePlayerData(
        players: [],
        totalBalance: 0.0,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  List<Player> filterPlayers(String query) {
    if (query.trim().isEmpty) return players;

    try {
      final queryLower = query.trim().toLowerCase();
      return players.where((player) {
        try {
          final nameMatch = player.name.trim().toLowerCase().contains(queryLower);
          final phoneMatch = player.phoneNumber.trim().contains(queryLower);
          return nameMatch || phoneMatch;
        } catch (e) {
          debugPrint('📋 SAFE PLAYER DATA: Filter error for player ${player.id}: $e');
          return false;
        }
      }).toList();
    } catch (e) {
      debugPrint('📋 SAFE PLAYER DATA: Critical filter error: $e');
      return [];
    }
  }

  String getDisplayName(Player player) {
    try {
      final name = player.name.trim();
      return name.isNotEmpty ? name : 'Unknown Player';
    } catch (e) {
      debugPrint('📋 SAFE PLAYER DATA: Display name error: $e');
      return 'Unknown Player';
    }
  }

  String getInitial(Player player) {
    try {
      final name = player.name.trim();
      if (name.isNotEmpty && name.length >= 1) {
        return name.substring(0, 1).toUpperCase();
      }
      return '?';
    } catch (e) {
      debugPrint('📋 SAFE PLAYER DATA: Initial error: $e');
      return '?';
    }
  }

  String getBalanceText(Player player) {
    try {
      final balance = player.balance.isNaN ? 0.0 : player.balance;
      return '${balance.toStringAsFixed(2)} ETB';
    } catch (e) {
      debugPrint('📋 SAFE PLAYER DATA: Balance text error: $e');
      return '0.00 ETB';
    }
  }
}
