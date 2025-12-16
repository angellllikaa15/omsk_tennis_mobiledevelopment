import 'match.dart';

enum TournamentStatus {
  upcoming,
  inProgress,
  completed,
}

enum TournamentStage {
  group,
  quarterfinal,
  semifinal,
  final_,
}

class Tournament {
  final String id;
  final String name;
  final DateTime date;
  final TournamentStatus status;
  final double price;
  final String? paymentLink;
  final String? paymentDetails;
  final TournamentStage? currentStage;
  final int? courtNumber;
  final Match? currentMatch;
  final Match? nextMatch;

  Tournament({
    required this.id,
    required this.name,
    required this.date,
    required this.status,
    required this.price,
    this.paymentLink,
    this.paymentDetails,
    this.currentStage,
    this.courtNumber,
    this.currentMatch,
    this.nextMatch,
  });

  bool get isPaid => price > 0;
  bool get hasPaymentLink => paymentLink != null && paymentLink!.isNotEmpty;
}

