enum ApplicationStatus {
  pending,
  accepted,
  rejected,
  paid,
  confirmed,
}

class TournamentApplication {
  final String id;
  final String tournamentId;
  final ApplicationStatus status;
  final DateTime submittedAt;
  final String? receiptPath;
  final bool isPaid;

  TournamentApplication({
    required this.id,
    required this.tournamentId,
    required this.status,
    required this.submittedAt,
    this.receiptPath,
    this.isPaid = false,
  });
}

