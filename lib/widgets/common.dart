import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:intl/intl.dart';

/// Small shared pieces used by many screens: loading / error / empty states,
/// status chips, snackbars and date formatting.

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? colors.error : colors.pink700,
      behavior: SnackBarBehavior.floating,
    ));
}

Future<bool> confirm(BuildContext context, String title, String message,
    {String yes = 'Yes', String no = 'No'}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(no)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(yes)),
      ],
    ),
  );
  return result ?? false;
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: colors.pink700));
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyView({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: colors.pink200),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: colors.secondaryText)),
          ],
        ),
      ),
    );
  }
}

/// Loads data once, and shows loading / error / the content.
/// Call `key.currentState?.reload()` (or pull down) to load again.
class AsyncView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  const AsyncView({super.key, required this.load, required this.builder});

  @override
  State<AsyncView<T>> createState() => AsyncViewState<T>();
}

class AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  Future<void> reload() async {
    final future = widget.load();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // shown by the FutureBuilder
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return ErrorView(message: snapshot.error.toString(), onRetry: reload);
        }
        return RefreshIndicator(
          color: colors.pink700,
          onRefresh: reload,
          child: widget.builder(context, snapshot.data as T),
        );
      },
    );
  }
}

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip(this.status, {super.key});

  static Color colorOf(String status) {
    switch (status) {
      case 'ACCEPTED':
      case 'SUCCESS':
      case 'VERIFIED':
      case 'COMPLETED':
      case 'APPROVED':
      case 'RESOLVED':
      case 'LIVE':
        return colors.success;
      case 'PENDING':
      case 'IN_PROGRESS':
      case 'WAITING':
      case 'OPEN':
      case 'PAYMENT_PENDING':
      case 'AWAITING_DOCTOR':
        return Colors.orange.shade800;
      case 'REJECTED':
      case 'CANCELLED':
      case 'FAILED':
        return colors.error;
      default:
        return colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorOf(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Rounded white card used across the app.
class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: colors.pink100),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

// ---------- Dates and money ----------

/// "2026-12-12" -> "12 Dec 2026"
String formatDate(dynamic date) {
  if (date == null) return '';
  try {
    return DateFormat('dd MMM yyyy').format(DateTime.parse(date.toString()));
  } catch (_) {
    return date.toString();
  }
}

/// "10:00:00" -> "10:00 AM"
String formatTime(dynamic time) {
  if (time == null) return '';
  try {
    final parts = time.toString().split(':');
    final dt = DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
    return DateFormat('hh:mm a').format(dt);
  } catch (_) {
    return time.toString();
  }
}

/// ISO date-time from the backend -> "12 Dec 2026, 10:00 AM" in the phone's time zone
String formatDateTime(dynamic value) {
  if (value == null) return '';
  try {
    return DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(value.toString()).toLocal());
  } catch (_) {
    return value.toString();
  }
}

String money(dynamic amount) {
  if (amount == null) return '₹0';
  final value = num.tryParse(amount.toString()) ?? 0;
  return '₹${value == value.roundToDouble() ? value.toInt() : value.toStringAsFixed(2)}';
}
