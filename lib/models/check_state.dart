import 'analysis_result.dart';

/// Why a check failed — drives which copy variant `ErrorView` renders.
/// `overload` covers 429 (rate limit / daily AI budget exhausted) and 503
/// (budget-check failed, fail-closed): both are "system busy," not a
/// connectivity problem, so they share a reassuring copy variant distinct
/// from every other failure (400/500/timeout/network/parse errors).
enum ErrorKind { generic, overload }

/// The checker screen's state machine, as a sealed hierarchy rather than
/// an enum + nullable fields — invalid combinations (e.g. "loading" with
/// a non-null result) aren't representable, and `build` gets a
/// compiler-enforced exhaustive `switch`. See the plan's Technical
/// Approach for the rationale.
sealed class CheckState {
  const CheckState();
}

class Idle extends CheckState {
  final bool overLimit;
  final String text;

  const Idle({this.overLimit = false, this.text = ''});
}

class Loading extends CheckState {
  const Loading();
}

class Result extends CheckState {
  final AnalysisResult data;

  const Result(this.data);
}

class Failure extends CheckState {
  final ErrorKind kind;
  final String preservedText;
  final Duration? retryAfter;

  const Failure(this.kind, {required this.preservedText, this.retryAfter});
}
