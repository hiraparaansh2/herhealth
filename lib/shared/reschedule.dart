import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';
import 'package:intl/intl.dart';

/// Lets the patient or the doctor ask to move an appointment to another free slot.
/// The appointment time does NOT change here: the other person must approve first.
/// POST /api/appointments/{publicId}/reschedule
/// Returns true when a request was sent.
Future<bool> showRescheduleDialog(BuildContext context, Map<String, dynamic> appointment) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _RescheduleSheet(appointment: appointment),
  );
  return result ?? false;
}

class _RescheduleSheet extends StatefulWidget {
  final Map<String, dynamic> appointment;

  const _RescheduleSheet({required this.appointment});

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> {
  final TextEditingController _reason = TextEditingController();
  DateTime? _date;
  List _slots = [];
  String? _time;
  bool _loadingSlots = false;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _time = null;
      _slots = [];
      _loadingSlots = true;
      _error = null;
    });
    try {
      final day = DateFormat('yyyy-MM-dd').format(picked);
      final List slots =
          await ApiService.get('doctors/${widget.appointment['doctorPublicId']}/available-slots?date=$day');
      _slots = slots.where((s) => s['available'] == true).toList();
    } on ApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loadingSlots = false);
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ApiService.post('appointments/${widget.appointment['publicId']}/reschedule', {
        'newDate': DateFormat('yyyy-MM-dd').format(_date!),
        'newStartTime': _time,
        'reason': _reason.text.trim(),
      });
      if (!mounted) return;
      showMessage(context, 'Request sent. The other person must approve it.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      setState(() {
        _sending = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.appointment;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Request reschedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Current: ${formatDate(a['date'])}, ${formatTime(a['startTime'])}',
                style: const TextStyle(color: colors.secondaryText)),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(_date == null ? 'Choose a new date' : DateFormat('dd MMM yyyy').format(_date!)),
            ),
            const SizedBox(height: 10),
            if (_loadingSlots)
              const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
            if (!_loadingSlots && _date != null && _slots.isEmpty && _error == null)
              const Text('No free slots on this date.', style: TextStyle(color: colors.secondaryText)),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final slot in _slots)
                  ChoiceChip(
                    label: Text(formatTime(slot['startTime'])),
                    selected: _time == slot['startTime'],
                    selectedColor: colors.pink200,
                    onSelected: (_) => setState(() => _time = slot['startTime']),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reason,
              maxLength: 300,
              decoration: const InputDecoration(labelText: 'Reason (optional)', border: OutlineInputBorder()),
            ),
            if (_error != null) Text(_error!, style: const TextStyle(color: colors.error)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _time == null || _sending ? null : _send,
                style: ElevatedButton.styleFrom(backgroundColor: colors.pink700, foregroundColor: Colors.white),
                child: Text(_sending ? 'Sending...' : 'Send request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
