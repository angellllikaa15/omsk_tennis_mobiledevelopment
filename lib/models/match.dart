class Match {
  final String id;
  final String tournamentId;
  final DateTime startTime;
  final DateTime endTime;
  final int? courtNumber;
  final String? player1Score;
  final String? player2Score;
  final bool isCompleted;
  final Match? nextMatch;
  final String? player1Name;
  final String? player2Name;
  final double? player1Rating;
  final double? player2Rating;

  Match({
    required this.id,
    required this.tournamentId,
    required this.startTime,
    required this.endTime,
    this.courtNumber,
    this.player1Score,
    this.player2Score,
    this.isCompleted = false,
    this.nextMatch,
    this.player1Name,
    this.player2Name,
    this.player1Rating,
    this.player2Rating,
  });

  String get scoreDisplay {
    if (player1Score != null && player2Score != null) {
      return '$player1Score - $player2Score';
    }
    return 'Ожидается';
  }
}
