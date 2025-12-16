import 'package:flutter/foundation.dart';

import '../models/application.dart';
import '../models/match.dart';
import '../models/tournament.dart';
import 'notification_service.dart';

enum DemoStage {
  initial,
  waitingConfirmation,
  accepted24h,
  accepted3h,
  accepted1h,
  tournamentStarted,
}

class DemoService extends ChangeNotifier {
  static final DemoService instance = DemoService._internal();
  factory DemoService() => instance;
  DemoService._internal();

  DemoStage _currentStage = DemoStage.initial;
  Tournament? _tournament;
  TournamentApplication? _application;
  DateTime _demoTime = DateTime.now();
  String? _currentMessage;

  DemoStage get currentStage => _currentStage;
  Tournament? get tournament => _tournament;
  TournamentApplication? get application => _application;
  DateTime get demoTime => _demoTime;
  String? get currentMessage => _currentMessage;

  bool get canGoNext => _currentStage.index < DemoStage.values.length - 1;
  bool get canGoPrevious => _currentStage.index > 0;

  String get stageDescription {
    switch (_currentStage) {
      case DemoStage.initial:
        return 'Начало: Карточка турнира на главной странице. Пользователь видит информацию о предстоящем турнире и может подать заявку.';
      case DemoStage.waitingConfirmation:
        return 'Ожидание подтверждения: Заявка отправлена и оплачена, пользователь видит статус на главной странице.';
      case DemoStage.accepted24h:
        return '24 часа до турнира: Заявка принята! Появляется окно для подтверждения участия. Отправляется пуш-уведомление за 24 часа.';
      case DemoStage.accepted3h:
        return '3 часа до турнира: Отправляется пуш-уведомление за 3 часа до начала турнира.';
      case DemoStage.accepted1h:
        return '1 час до турнира: произойдет автоматическое подтверждение';
      case DemoStage.tournamentStarted:
        return 'Турнир начался: Карточка показывает детали матча - этап, корт, счет, следующий матч.';
    }
  }

  void initialize() {
    _tournament = Tournament(
      id: '1',
      name: 'Летний турнир Омский теннис',
      date: DateTime.now().add(const Duration(days: 1)),
      status: TournamentStatus.upcoming,
      price: 1500,
      paymentLink: 'https://pay.example.com/tournament/1',
      paymentDetails:
          'СБЕРБАНК\nНомер карты: 1234 5678 9012 3456\nПолучатель: ИП Иванов И.И.',
    );

    _application = null;
    _currentStage = DemoStage.initial;
    _demoTime = DateTime.now();
    _updateStageData();
    notifyListeners();
  }

  void nextStage() {
    if (!canGoNext) return;

    final currentIndex = _currentStage.index;
    _currentStage = DemoStage.values[currentIndex + 1];
    _updateStageData();
    _sendNotificationIfNeeded();
    notifyListeners();
  }

  void previousStage() {
    if (!canGoPrevious) return;

    final currentIndex = _currentStage.index;
    _currentStage = DemoStage.values[currentIndex - 1];
    _updateStageData();
    _sendNotificationIfNeeded();
    notifyListeners();
  }

  void goToStage(DemoStage stage) {
    _currentStage = stage;
    _updateStageData();
    _sendNotificationIfNeeded();
    notifyListeners();
  }

  void _sendNotificationIfNeeded() {
    Future.delayed(const Duration(seconds: 1), () {
      switch (_currentStage) {
        case DemoStage.accepted24h:
          NotificationService.instance.showNotificationNow(
            title: 'Напоминание о турнире',
            body: 'До начала турнира осталось 24 часа. Подтвердите участие!',
            id: 1,
          );
          break;
        case DemoStage.accepted3h:
          NotificationService.instance.showNotificationNow(
            title: 'Турнир скоро начнется',
            body: 'До начала турнира осталось 3 часа. Удачи!',
            id: 2,
          );
          break;
        case DemoStage.accepted1h:
          break;
        default:
          break;
      }
    });
  }

  void _updateStageData() {
    final baseTournament = Tournament(
      id: '1',
      name: 'Летний турнир Омский теннис',
      date: DateTime.now().add(const Duration(days: 1)),
      status: TournamentStatus.upcoming,
      price: 1500,
      paymentLink: 'https://pay.example.com/tournament/1',
      paymentDetails:
          'СБЕРБАНК\nНомер карты: 1234 5678 9012 3456\nПолучатель: ИП Иванов И.И.',
    );

    switch (_currentStage) {
      case DemoStage.initial:
        _tournament = baseTournament;
        _application = null;
        _demoTime = DateTime.now();
        break;

      case DemoStage.waitingConfirmation:
        _tournament = baseTournament;
        _application = TournamentApplication(
          id: '1',
          tournamentId: _tournament!.id,
          status: ApplicationStatus.paid,
          submittedAt: DateTime.now(),
          receiptPath: '/path/to/receipt.jpg',
          isPaid: true,
        );
        _demoTime = DateTime.now();
        break;

      case DemoStage.accepted24h:
        _demoTime = _tournament!.date.subtract(const Duration(hours: 24));
        _application = TournamentApplication(
          id: '1',
          tournamentId: _tournament!.id,
          status: ApplicationStatus.accepted,
          submittedAt: DateTime.now().subtract(const Duration(days: 1)),
          receiptPath: '/path/to/receipt.jpg',
          isPaid: true,
        );
        _tournament = baseTournament;
        break;

      case DemoStage.accepted3h:
        _demoTime = _tournament!.date.subtract(const Duration(hours: 3));
        _tournament = baseTournament;
        break;

      case DemoStage.accepted1h:
        _demoTime = _tournament!.date.subtract(const Duration(hours: 1));
        _tournament = baseTournament;
        break;

      case DemoStage.tournamentStarted:
        _demoTime = _tournament!.date;
        _tournament = Tournament(
          id: baseTournament.id,
          name: baseTournament.name,
          date: baseTournament.date,
          status: TournamentStatus.inProgress,
          price: baseTournament.price,
          paymentLink: baseTournament.paymentLink,
          paymentDetails: baseTournament.paymentDetails,
          currentStage: TournamentStage.group,
          courtNumber: 3,
          currentMatch: Match(
            id: '1',
            tournamentId: baseTournament.id,
            startTime: baseTournament.date,
            endTime:
                baseTournament.date.add(const Duration(hours: 1, minutes: 30)),
            courtNumber: 3,
            player1Score: '6',
            player2Score: '4',
            isCompleted: true,
            player1Name: 'Команда А',
            player2Name: 'Команда Б',
            player1Rating: 4.5,
            player2Rating: 3.8,
          ),
          nextMatch: Match(
            id: '2',
            tournamentId: baseTournament.id,
            startTime: baseTournament.date.add(const Duration(hours: 2)),
            endTime:
                baseTournament.date.add(const Duration(hours: 3, minutes: 30)),
            courtNumber: 5,
            player1Name: 'Команда В',
            player2Name: 'Команда Г',
            player1Rating: 4.2,
            player2Rating: 4.0,
          ),
        );
        break;
    }
  }

  void submitApplication() {
    if (_tournament == null) return;

    _application = TournamentApplication(
      id: '1',
      tournamentId: _tournament!.id,
      status: ApplicationStatus.pending,
      submittedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void confirmPayment(String? receiptPath) {
    if (_application == null) return;

    _application = TournamentApplication(
      id: _application!.id,
      tournamentId: _application!.tournamentId,
      status: ApplicationStatus.paid,
      submittedAt: _application!.submittedAt,
      receiptPath: receiptPath,
      isPaid: true,
    );
    notifyListeners();
  }

  void acceptApplication() {
    if (_application == null) return;

    _application = TournamentApplication(
      id: _application!.id,
      tournamentId: _application!.tournamentId,
      status: ApplicationStatus.accepted,
      submittedAt: _application!.submittedAt,
      receiptPath: _application!.receiptPath,
      isPaid: _application!.isPaid,
    );
    notifyListeners();
  }

  void confirmParticipation() {
    notifyListeners();
  }
}
