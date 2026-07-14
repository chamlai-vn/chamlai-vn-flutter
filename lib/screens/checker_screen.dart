import 'package:flutter/material.dart';

import '../models/analysis_result.dart';
import '../models/check_state.dart';
import '../services/analyze_service.dart';
import '../widgets/app_header.dart';
import '../widgets/error_view.dart';
import '../widgets/idle_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/result_view.dart';

const int _maxChars = 5000;
const _spinnerShowDelay = Duration(milliseconds: 250);
const _loadingMinFloor = Duration(milliseconds: 1000);

sealed class _Outcome {}

class _Ok extends _Outcome {
  final AnalysisResult data;
  _Ok(this.data);
}

class _Err extends _Outcome {
  final AnalyzeException error;
  _Err(this.error);
}

class CheckerScreen extends StatefulWidget {
  final AnalyzeService? service;

  const CheckerScreen({super.key, this.service});

  @override
  State<CheckerScreen> createState() => _CheckerScreenState();
}

class _CheckerScreenState extends State<CheckerScreen> {
  final _textController = TextEditingController();
  late final AnalyzeService _service = widget.service ?? AnalyzeService();

  CheckState _state = const Idle();
  bool _inFlight = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<_Outcome> _runAnalyze(String text) async {
    try {
      final result = await _service.analyze(text);
      return _Ok(result);
    } on AnalyzeException catch (e) {
      return _Err(e);
    }
  }

  Future<void> _handleSubmit() async {
    if (_inFlight) return; // double-tap / repeat-submit guard
    final text = _textController.text.trim();
    if (text.isEmpty || text.runes.length > _maxChars) return;

    _inFlight = true;
    final resultFuture = _runAnalyze(text);

    // Two-threshold race: don't show the spinner at all if the response
    // beats a short delay (avoids a flash on near-instant responses).
    final early = await Future.any<_RaceSignal>([
      resultFuture.then((o) => _RaceSignal.settled(o)),
      Future.delayed(_spinnerShowDelay).then((_) => _RaceSignal.timedOut()),
    ]);

    if (!mounted) return;

    if (early.outcome != null) {
      _finish(early.outcome!);
      return;
    }

    // Slow path: show loading, enforce a minimum display floor measured
    // from when the spinner actually appeared (not from submit) so it
    // never flashes for a barely-late response either.
    setState(() => _state = const Loading());
    final shownAt = DateTime.now();
    final outcome = await resultFuture;
    final elapsed = DateTime.now().difference(shownAt);
    final remaining = _loadingMinFloor - elapsed;
    if (remaining > Duration.zero) {
      await Future.delayed(remaining);
    }
    if (!mounted) return;
    _finish(outcome);
  }

  void _finish(_Outcome outcome) {
    _inFlight = false;
    switch (outcome) {
      case _Ok(:final data):
        setState(() => _state = Result(data));
      case _Err(:final error):
        setState(() {
          _state = Failure(
            error.kind,
            preservedText: _textController.text,
            retryAfter: error.retryAfter,
          );
        });
    }
  }

  void _handleRetry() {
    final failure = _state;
    if (failure is Failure) _textController.text = failure.preservedText;
    setState(() => _state = const Idle());
  }

  void _handleReset() {
    _textController.clear();
    setState(() => _state = const Idle());
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = switch (_state) {
      Idle() => IdleView(controller: _textController, onSubmit: _handleSubmit),
      Loading() => const LoadingView(),
      Result(:final data) => ResultView(data: data, onReset: _handleReset),
      Failure(:final kind, :final retryAfter) =>
        ErrorView(kind: kind, retryAfter: retryAfter, onRetry: _handleRetry),
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 64),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppHeader(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(key: ValueKey(_state.runtimeType), child: body),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RaceSignal {
  final _Outcome? outcome;
  _RaceSignal.settled(this.outcome);
  _RaceSignal.timedOut() : outcome = null;
}
