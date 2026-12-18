part of 'ez_editor.dart';

/// A function that runs in an isolate and returns a result.
typedef IsolateRunnable<Req, Res> = Res Function(Req req);

/// A callback invoked with an isolate result.
typedef IsolateCallback<Res> = void Function(Res res);

/// Runs requests on a background isolate. Taskers with the same runnable
/// share one isolate for the life of the app, so an editor spawns none when
/// it mounts, and state the runnable keeps in the isolate, such as compiled
/// grammars, outlives any one editor.
///
/// Each tasker keeps at most one request waiting behind the running one, and
/// a newer request replaces it: only the latest result is wanted, so typing
/// never queues up stale work.
class _IsolateTasker<Req, Res> {
  new(this.name, IsolateRunnable<Req, Res> runnable)
    : _worker = _shared(runnable);

  static final Map<Function, IsolateManager<dynamic, dynamic>> _workers = {};

  final String name;
  final IsolateManager<Res, Req> _worker;
  bool _closed = false;
  bool _running = false;
  _IsolateTask<Req, Res>? _waiting;

  /// The isolate running [runnable], spawned on first use.
  static IsolateManager<Res, Req> _shared<Req, Res>(
    IsolateRunnable<Req, Res> runnable,
  ) => _workers.putIfAbsent(
    runnable,
    () => IsolateManager<Res, Req>.create(runnable),
  ) as IsolateManager<Res, Req>;

  void run(Req req, IsolateCallback<Res> callback) {
    if (_closed) {
      return;
    }
    if (_running) {
      _waiting = _IsolateTask(req, callback);
      return;
    }
    _running = true;
    unawaited(
      _worker
          .compute(req)
          .then(
            (result) {
              if (!_closed) {
                callback(result);
              }
            },
            onError: (Object error, StackTrace stack) {
              FlutterError.reportError(
                FlutterErrorDetails(
                  exception: error,
                  stack: stack,
                  library: 're_editor',
                  context: ErrorDescription('while running $name'),
                ),
              );
            },
          )
          .whenComplete(() {
            _running = false;
            final waiting = _waiting;
            _waiting = null;
            if (waiting != null) {
              run(waiting.req, waiting.callback);
            }
          }),
    );
  }

  /// Drops the waiting request and any result still to come. The shared
  /// isolate keeps running for other taskers.
  void close() {
    _closed = true;
    _waiting = null;
  }
}

class _IsolateTask<Req, Res> {
  const new(this.req, this.callback);

  final Req req;
  final IsolateCallback<Res> callback;
}
