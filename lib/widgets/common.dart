import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:intl/intl.dart';

/// Shared UI helpers used by the API-backed screens.

String formatDate(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);

String formatMoney(double? v) => v == null ? '-' : '₹${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)}';

String prettyEnum(String value) {
  final s = value.replaceAll('_', ' ').toLowerCase();
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

Color statusColor(String status) {
  switch (status) {
    case 'REQUESTED':
      return Colors.orange;
    case 'CONFIRMED':
      return colors.lightBlue700;
    case 'COMPLETED':
      return colors.success;
    case 'CANCELLED':
    case 'INACTIVE':
      return colors.error;
    case 'ACTIVE':
      return colors.success;
    default:
      return colors.grey;
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Text(prettyEnum(status), style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return ListView(
      // ListView so RefreshIndicator still works on an empty screen
      children: [
        const SizedBox(height: 120),
        Icon(icon, size: 64, color: colors.pink200),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(color: colors.secondaryText, fontSize: 16)),
      ],
    );
  }
}

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 120),
        const Icon(Icons.cloud_off, size: 64, color: colors.grey),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
            style: FilledButton.styleFrom(backgroundColor: colors.pink500),
          ),
        ),
      ],
    );
  }
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? colors.error : colors.success,
    ));
}

/// Asks the user to confirm; returns true if they agreed.
Future<bool> confirmDialog(BuildContext context, String title, String message, {String confirmLabel = 'Yes'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: colors.pink500),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// A card summarising one appointment, used by patient, doctor and admin screens.
class AppointmentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final DateTime date;
  final String time;
  final String type;
  final String? reason;
  final String? notes;
  final double? fee;
  final String? paymentStatus;
  final List<Widget> actions;

  const AppointmentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
    required this.time,
    required this.type,
    this.reason,
    this.notes,
    this.fee,
    this.paymentStatus,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colors.cardBackground,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.pink100,
                  child: Icon(type == 'VIDEO' ? Icons.videocam : Icons.local_hospital, color: colors.pink700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(subtitle, style: const TextStyle(color: colors.secondaryText)),
                    ],
                  ),
                ),
                StatusChip(status),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _info(Icons.calendar_today, formatDate(date)),
                _info(Icons.access_time, time),
                _info(Icons.category_outlined, prettyEnum(type)),
                if (fee != null) _info(Icons.currency_rupee, '${formatMoney(fee)} · ${prettyEnum(paymentStatus ?? '')}'),
              ],
            ),
            if (reason != null && reason!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Reason: $reason'),
            ],
            if (notes != null && notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text("Doctor's notes: $notes", style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.pink500),
          const SizedBox(width: 4),
          Text(text),
        ],
      );
}
