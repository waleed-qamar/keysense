/// How much context KeySense associates with keyboard activity (PRD §12.4).
enum TrackingMode {
  /// Global counts, sessions, and application attribution.
  standard,

  /// Global counts and sessions, but no application is ever written to disk.
  private,

  /// Nothing is collected.
  paused;

  bool get collectsAnything => this != TrackingMode.paused;
  bool get attributesApplications => this == TrackingMode.standard;
}

/// Why a session ended. Stored so that anomalous history — a machine that
/// sleeps mid-sentence, a crash — is explainable rather than mysterious.
enum SessionCloseReason {
  idle,
  lock,
  suspend,
  shutdown,
  pause,
  exit,
  crash;

  String get storageValue => name;

  static SessionCloseReason fromStorage(String v) =>
      SessionCloseReason.values.firstWhere((e) => e.name == v,
          orElse: () => SessionCloseReason.crash);
}

/// Overall health of the capture subsystem, surfaced in the tray, the title
/// bar, and Diagnostics.
///
/// The [error] state exists because the worst possible failure is appearing to
/// track while not tracking — that would poison trust faster than a crash.
enum TrackingHealth { active, paused, error, starting }
