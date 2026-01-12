class EventLog {
  final String event;
  final String description;
  final DateTime time;

  EventLog(this.event, this.description, this.time);
}

class EventLogService {
  static final List<EventLog> _logs = [];

  static List<EventLog> get logs => List.unmodifiable(_logs);

  static void add(String event, String description) {
    _logs.insert(0, EventLog(event, description, DateTime.now()));
    if (_logs.length > 20) _logs.removeLast();
  }
}
