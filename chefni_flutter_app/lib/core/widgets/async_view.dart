import 'package:flutter/material.dart';

import '../network/api_client.dart';
import '../theme/app_theme.dart';
import 'chefni_ui.dart';
import 'shimmer_box.dart';

/// Renders a future with consistent loading, error and empty states, and a
/// retry that actually re-runs the request. Screens use this instead of each
/// hand-rolling a spinner.
///
/// Pass [watch] (e.g. the active filter) instead of a changing widget `key`
/// when a screen refetches on some value changing. A changing `key` tears
/// down and rebuilds this whole widget, which drops any already-loaded data
/// behind a full-screen spinner. [watch] instead keeps the previous data on
/// screen with a thin top progress bar while the new request is in flight.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({
    super.key,
    required this.load,
    required this.builder,
    this.emptyCheck,
    this.emptyBuilder,
    this.loadingBuilder,
    this.watch,
  });

  /// Called on first build, on every retry / refresh, and whenever [watch]
  /// changes.
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, VoidCallback reload) builder;

  /// Returns true when [T] carries no rows, so the empty state shows instead.
  final bool Function(T data)? emptyCheck;
  final WidgetBuilder? emptyBuilder;
  final WidgetBuilder? loadingBuilder;

  /// Re-runs [load] when this changes between builds, without discarding
  /// whatever data is already on screen.
  final Object? watch;

  @override
  State<AsyncView<T>> createState() => AsyncViewState<T>();
}

class AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future;
  T? _lastData;
  bool _isRevalidating = false;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  void didUpdateWidget(AsyncView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.watch != oldWidget.watch) {
      _refetch();
    }
  }

  void reload() => _refetch(keepData: false);

  /// [keepData] false clears the stale-data view (a real "try again" after a
  /// genuine error); true is the quiet background refetch from [watch].
  void _refetch({bool keepData = true}) {
    if (!keepData) _lastData = null;
    setState(() {
      _isRevalidating = keepData && _lastData != null;
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          final stale = _lastData;
          if (stale != null) {
            return _buildStaleWithProgress(context, stale);
          }
          return widget.loadingBuilder?.call(context) ?? const _Skeleton();
        }

        if (snapshot.hasError) {
          final stale = _lastData;
          if (stale != null) {
            // A background revalidation failed — keep showing what we had
            // rather than replacing a working screen with an error panel.
            return widget.builder(context, stale, reload);
          }
          return ErrorState(error: snapshot.error!, onRetry: reload);
        }

        final data = snapshot.data as T;
        _lastData = data;
        _isRevalidating = false;

        if (widget.emptyCheck?.call(data) ?? false) {
          return widget.emptyBuilder?.call(context) ?? const _Empty();
        }

        return widget.builder(context, data, reload);
      },
    );
  }

  Widget _buildStaleWithProgress(BuildContext context, T stale) {
    if (widget.emptyCheck?.call(stale) ?? false) {
      return widget.emptyBuilder?.call(context) ?? const _Empty();
    }
    return Stack(
      children: [
        widget.builder(context, stale, reload),
        if (_isRevalidating)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              minHeight: 2.5,
              color: AppTheme.coralPrimary,
              backgroundColor: Colors.transparent,
            ),
          ),
      ],
    );
  }
}

/// Generic first-load placeholder for screens that don't pass their own
/// [AsyncView.loadingBuilder] — a shimmering stand-in shape rather than a
/// bare spinner.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: 160, height: 16),
            SizedBox(height: 18),
            ShimmerBox(width: double.infinity, height: 70, radius: 16),
            SizedBox(height: 18),
            ShimmerCardGrid(itemCount: 4),
          ],
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 30),
          child: Text(
            'Nothing here yet.',
            style: AppTheme.body(size: 14, color: AppTheme.mutedText),
          ),
        ),
      );
}

/// Error panel that distinguishes connectivity problems from server errors,
/// so a stopped API reads differently from a genuine failure.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final api = error is ApiException ? error as ApiException : null;
    final isNetwork = api == null || api.isNetworkError;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isNetwork ? Icons.wifi_off_rounded : Icons.error_outline,
              size: 40,
              color: AppTheme.mutedText,
            ),
            const SizedBox(height: 14),
            Text(
              isNetwork ? "Can't reach Chefni" : 'Something went wrong',
              style: AppTheme.display(size: 16),
            ),
            const SizedBox(height: 8),
            Text(
              api?.message ?? error.toString(),
              textAlign: TextAlign.center,
              style: AppTheme.body(
                size: 13,
                color: AppTheme.mutedText,
                height: 1.5,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: 160,
                child: ChefniPrimaryButton(
                  label: 'Try again',
                  glow: false,
                  onPressed: onRetry,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows an API error as a snackbar — for actions rather than page loads.
void showApiError(BuildContext context, Object error) {
  final message = error is ApiException ? error.message : error.toString();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: AppTheme.body(size: 13.5, color: Colors.white)),
      backgroundColor: AppTheme.alertRed,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
