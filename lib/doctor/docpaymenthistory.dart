import 'package:flutter/material.dart';
import 'package:herhealth/shared/payment_list.dart';

/// Profile drawer: payments received and total earnings.
class docpaymenthistory extends StatelessWidget {
  const docpaymenthistory({super.key});

  @override
  Widget build(BuildContext context) => const PaymentListScreen(showAppBar: false);
}
