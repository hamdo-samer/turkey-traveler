import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/emergency_repository.dart';

class SosButton extends ConsumerStatefulWidget {
  const SosButton({super.key, this.compact = false});
  final bool compact;
  @override ConsumerState<SosButton> createState() => _SosButtonState();
}
class _SosButtonState extends ConsumerState<SosButton> {
  bool _sending = false;
  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      final result = await ref.read(emergencyServiceProvider).send();
      if (!mounted) return;
      final embassy = result.nearestEmbassy?['phone'] as String?;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(embassy == null ? 'Emergency details ready. Call 112.' : 'Emergency details ready. Call 112. Mission: $embassy')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    } finally { if (mounted) setState(() => _sending = false); }
  }
  @override Widget build(BuildContext context) => Semantics(button: true, label: 'Emergency SOS', child: FilledButton.icon(
    key: const Key('sosButton'), onPressed: _sending ? null : _send, icon: _sending
      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
      : const Icon(Icons.sos_rounded),
    label: Text(_sending ? 'Sending location…' : 'Emergency SOS'),
    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB63C36), foregroundColor: Colors.white,
      padding: EdgeInsetsDirectional.fromSTEB(widget.compact ? 14 : 20, 15, widget.compact ? 14 : 20, 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
  ));
}
