import 'package:flutter/material.dart';
import 'package:herhealth/shared/payment_list.dart';

/// Patient payment history (shared/payment_list.dart).
class paymenthistory extends StatelessWidget {
  final bool showAppBar;

  const paymenthistory({super.key, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    return PaymentListScreen(showAppBar: showAppBar);
  }
}
