import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/widgets/common.dart';

/// Payment history. Patient: payments made. Doctor: payments received, with earnings on top.
/// GET /api/payments/my   (+ GET /api/doctors/earnings for the doctor)
class PaymentListScreen extends StatelessWidget {
  final bool showAppBar;

  const PaymentListScreen({super.key, this.showAppBar = true});

  Future<Map<String, dynamic>> _load() async {
    final List payments = await ApiService.get('payments/my');
    Map<String, dynamic>? earnings;
    if (Session.isDoctor) {
      try {
        earnings = Map<String, dynamic>.from(await ApiService.get('doctors/earnings'));
      } on ApiException {
        earnings = null; // the doctor has not created the profile yet
      }
    }
    return {'payments': payments, 'earnings': earnings};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: showAppBar ? AppBar(title: Text(Session.isDoctor ? 'Payments & Earnings' : 'Payment History')) : null,
      body: AsyncView<Map<String, dynamic>>(
        load: _load,
        builder: (context, data) {
          final List payments = data['payments'];
          final Map<String, dynamic>? earnings = data['earnings'];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (earnings != null)
                Row(children: [
                  _total('Total earnings', money(earnings['totalEarnings'])),
                  const SizedBox(width: 10),
                  _total('This month', money(earnings['thisMonthEarnings'])),
                  const SizedBox(width: 10),
                  _total('Paid visits', '${earnings['totalPaidAppointments']}'),
                ]),
              if (earnings != null) const SizedBox(height: 12),
              if (payments.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: EmptyView(icon: Icons.receipt_long, message: 'No payments yet.'),
                ),
              for (final p in payments)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text('Dr. ${p['doctorName']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        Text(money(p['amount']),
                            style: const TextStyle(fontWeight: FontWeight.w800, color: colors.pink700)),
                      ]),
                      const SizedBox(height: 4),
                      Text('Appointment on ${formatDate(p['appointmentDate'])}',
                          style: const TextStyle(color: colors.secondaryText)),
                      const SizedBox(height: 6),
                      Row(children: [
                        Text('${p['paymentMethod']}'.replaceAll('_', ' '), style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 8),
                        StatusChip(p['paymentStatus']),
                        const Spacer(),
                        Text(formatDateTime(p['paidAt'] ?? p['createdAt']),
                            style: const TextStyle(fontSize: 11, color: colors.secondaryText)),
                      ]),
                      if (p['paymentStatus'] == 'REFUNDED')
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Refunded because the appointment was cancelled or rejected.',
                              style: TextStyle(fontSize: 12, color: colors.secondaryText)),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const Text('All payments in this project are demo payments. No real money moves.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: colors.secondaryText)),
            ],
          );
        },
      ),
    );
  }

  Widget _total(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: colors.pink100, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.pink900)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
        ]),
      ),
    );
  }
}
