/// Errors the notices feature can show to the user.
///
/// The data layer turns transport errors into one of these, so the UI never
/// sees a raw exception or status code.
sealed class NoticesFailure implements Exception {
  const NoticesFailure();
}

/// The device is offline or the server could not be reached.
final class NoticesOfflineFailure extends NoticesFailure {
  const NoticesOfflineFailure();
}

/// The server answered with an error.
final class NoticesServerFailure extends NoticesFailure {
  const NoticesServerFailure();
}
