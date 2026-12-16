/// Why a session ended.
enum SessionEndReason {
  /// The user signed out.
  signedOut,

  /// The server rejected the token and it could not be renewed.
  expired,
}
