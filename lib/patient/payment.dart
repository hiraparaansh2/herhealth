import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// DEMO PAYMENT for one appointment. NO REAL MONEY IS TAKEN.
///
/// This is a college project, so there is no payment gateway. The flow is still the
/// real one, with the backend in charge:
///   1. POST /api/payments {appointmentPublicId, method}
///        -> the backend creates a PENDING payment. The amount is the appointment's fee,
///           taken from the database (the app cannot change it).
///   2. POST /api/payments/{id}/dev-confirm  -> the backend marks it SUCCESS
///      POST /api/payments/{id}/dev-fail     -> the backend marks it FAILED
///      (these two calls stand in for the gateway's answer)
///
/// The app never tells the backend "this is paid". The chat opens only when the
/// backend itself has stored SUCCESS for this appointment.
class payment extends StatefulWidget {
  final Map<String, dynamic> appointment;

  const payment({super.key, required this.appointment});

  @override
  State<payment> createState() => _paymentState();
}

class _paymentState extends State<payment> {
  // Value sent to the backend -> label and icon
  static const _methods = {
    'UPI': ('UPI', Icons.qr_code_2),
    'CARD': ('Credit / Debit Card', Icons.credit_card),
    'NET_BANKING': ('Net Banking', Icons.account_balance),
    'WALLET': ('Wallet', Icons.account_balance_wallet),
  };

  String _method = 'UPI';
  bool _busy = false;
  Map<String, dynamic>? _result; // the payment after confirm / fail

  Map<String, dynamic> get _a => widget.appointment;

  Future<void> _pay({required bool succeed}) async {
    setState(() => _busy = true);
    try {
      // Step 1: PENDING payment
      final created = Map<String, dynamic>.from(await ApiService.post('payments', {
        'appointmentPublicId': _a['publicId'],
        'method': _method,
      }));
      // Step 2: the demo "gateway" answers
      final done = Map<String, dynamic>.from(await ApiService.post(
          'payments/${created['publicId']}/${succeed ? 'dev-confirm' : 'dev-fail'}'));
      if (mounted) setState(() => _result = done);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Payment')),
      body: _result == null ? _form() : _receipt(_result!),
    );
  }

  Widget _form() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Clear label: this is a demonstration
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.shade300),
          ),
          child: const Row(children: [
            Icon(Icons.info_outline, color: Colors.brown),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'DEMO PAYMENT. This is a college project: no real money is charged and no bank is contacted.',
                style: TextStyle(color: Colors.brown, fontWeight: FontWeight.w600),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dr. ${_a['doctorName']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(_a['specialization'] ?? '', style: const TextStyle(color: colors.secondaryText)),
              const SizedBox(height: 8),
              Text('${formatDate(_a['date'])}  •  ${formatTime(_a['startTime'])} - ${formatTime(_a['endTime'])}'),
              const Divider(height: 24),
              Row(children: [
                const Expanded(child: Text('Consultation fee')),
                Text(money(_a['consultationFee']),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: colors.pink700)),
              ]),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('Choose a payment method', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        for (final entry in _methods.entries)
          AppCard(
            padding: EdgeInsets.zero,
            child: RadioListTile<String>(
              value: entry.key,
              groupValue: _method,
              activeColor: colors.pink700,
              onChanged: _busy ? null : (value) => setState(() => _method = value!),
              title: Text(entry.value.$1),
              secondary: Icon(entry.value.$2, color: colors.pink700),
            ),
          ),
        const SizedBox(height: 8),
        if (_busy) const Padding(padding: EdgeInsets.all(12), child: LoadingView()),
        if (!_busy) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _pay(succeed: true),
              icon: const Icon(Icons.lock),
              label: Text('Pay ${money(_a['consultationFee'])} (demo)'),
              style: ElevatedButton.styleFrom(backgroundColor: colors.pink700, foregroundColor: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: () => _pay(succeed: false),
              child: const Text('Simulate a failed payment', style: TextStyle(color: colors.secondaryText)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _receipt(Map<String, dynamic> p) {
    final success = p['paymentStatus'] == 'SUCCESS';
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(success ? Icons.check_circle : Icons.cancel, size: 84, color: success ? colors.success : colors.error),
          const SizedBox(height: 12),
          Text(success ? 'Payment successful (demo)' : 'Payment failed (demo)',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          AppCard(
            child: Column(children: [
              _line('Amount', money(p['amount'])),
              _line('Method', _methods[p['paymentMethod']]?.$1 ?? '${p['paymentMethod']}'),
              _line('Status', '${p['paymentStatus']}'),
              if (p['transactionId'] != null) _line('Transaction id', '${p['transactionId']}'),
            ]),
          ),
          Text(
            success
                ? 'The chat opens at the booked time, after the doctor accepts the appointment.'
                : 'Nothing was charged. You can try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: colors.secondaryText),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: success ? () => Navigator.pop(context, true) : () => setState(() => _result = null),
              style: ElevatedButton.styleFrom(backgroundColor: colors.pink700, foregroundColor: Colors.white),
              child: Text(success ? 'Continue' : 'Try again'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(color: colors.secondaryText))),
        Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
