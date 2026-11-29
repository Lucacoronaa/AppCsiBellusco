sealed class EventFailure implements Exception {
  const EventFailure();
}

final class UnknownEventFailure extends EventFailure {
  const UnknownEventFailure();
}
