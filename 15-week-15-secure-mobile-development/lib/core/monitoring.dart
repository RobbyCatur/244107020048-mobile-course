abstract interface class Monitoring {
  String get mode;
  Future<void> feedbackSent();
  Future<void> recordTestError();
}

class LocalMonitoring implements Monitoring {
  final events = <String>[];
  int errors = 0;
  @override
  String get mode => 'Lokal, tidak mengirim data';
  @override
  Future<void> feedbackSent() async => events.add('beta_feedback_sent:home');
  @override
  Future<void> recordTestError() async => errors++;
}
