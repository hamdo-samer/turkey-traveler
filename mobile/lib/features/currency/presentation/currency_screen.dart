import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/network/api_client.dart';
import '../data/currency_repository.dart';
import '../domain/currency_conversion.dart';

final currencyRepositoryProvider = Provider((ref) => CurrencyRepository(ApiClient.instance));

class CurrencyScreen extends ConsumerStatefulWidget {
  const CurrencyScreen({super.key});
  @override ConsumerState<CurrencyScreen> createState() => _CurrencyScreenState();
}
class _CurrencyScreenState extends ConsumerState<CurrencyScreen> {
  final _amount = TextEditingController(text: '100');
  final _picker = ImagePicker();
  String _currency = 'USD';
  String _priceCategory = 'restaurant';
  int _priceLevel = 2;
  CurrencyRates? _rates;
  double? _priceTry;
  Map<String,dynamic>? _priceAssessment;
  String? _confidence, _error;
  bool _busy = false;
  @override void dispose() { _amount.dispose(); super.dispose(); }
  Future<void> _load() async {
    setState(() { _busy = true; _error = null; });
    try { final rates = await ref.read(currencyRepositoryProvider).rates(); if (mounted) setState(() => _rates = rates); }
    catch (error) { if (mounted) setState(() => _error = error.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _scan() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80, maxWidth: 1400);
      if (image == null) return;
      setState(() { _busy = true; _error = null; });
      final result = await ref.read(currencyRepositoryProvider).readPrice(await image.readAsBytes(), category: _priceCategory, priceLevel: _priceLevel);
      if (mounted) setState(() { _priceTry = result['amount'] is num ? (result['amount'] as num).toDouble() : null; _confidence = result['confidence'] as String?; _priceAssessment = result['priceAssessment'] as Map<String,dynamic>?; if (_priceTry == null) _error = 'No price could be read. Please enter it manually.'; });
    } catch (error) { if (mounted) setState(() => _error = error.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => _load()); }
  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rate = _rates?.tryPerUnit[_currency];
    final value = double.tryParse(_amount.text);
    final converted = value != null && value.isFinite && value >= 0 && rate != null ? convertFromTry(value, rate) : null;
    final scannedConverted = _priceTry != null && rate != null ? convertFromTry(_priceTry!, rate) : null;
    return Scaffold(appBar: AppBar(title: Text(l10n.currency), actions: [IconButton(onPressed: _busy ? null : _load, icon: const Icon(Icons.refresh_rounded))]), body: ListView(padding: const EdgeInsetsDirectional.all(20), children: [
      Text(l10n.rateDate, style: Theme.of(context).textTheme.bodyLarge), const SizedBox(height: 18),
      TextField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: '${l10n.amount} (TRY)'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 12), DropdownButtonFormField<String>(value: _currency, decoration: InputDecoration(labelText: l10n.convertTo), items: const ['USD','EUR','GBP','SAR','RUB','CNY','AED','CAD'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setState(() => _currency = v ?? 'USD')),
      const SizedBox(height: 12), FilledButton.icon(onPressed: _busy ? null : _load, icon: const Icon(Icons.currency_exchange_rounded), label: Text(l10n.convert)),
      if (converted != null) Padding(padding: const EdgeInsetsDirectional.only(top: 14), child: Card(child: Padding(padding: const EdgeInsetsDirectional.all(18), child: Text('${value!.toStringAsFixed(2)} TRY ≈ ${converted.toStringAsFixed(2)} $_currency', style: Theme.of(context).textTheme.titleLarge)))),
      if (_rates != null) Padding(padding: const EdgeInsetsDirectional.only(top: 8), child: Text('Rate date: ${_rates!.updatedAt}', style: Theme.of(context).textTheme.bodySmall)),
      const Divider(height: 36), Text(l10n.priceReader, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 6), Text(l10n.priceFairness), const SizedBox(height: 12),
      Row(children: [
        Expanded(child: DropdownButtonFormField<String>(value: _priceCategory, decoration: InputDecoration(labelText: l10n.allCategories), items: [
          DropdownMenuItem(value:'restaurant',child:Text(l10n.restaurant)), DropdownMenuItem(value:'hotel',child:Text(l10n.hotel)),
          DropdownMenuItem(value:'activity',child:Text(l10n.activity)), DropdownMenuItem(value:'landmark',child:Text(l10n.landmark)),
        ], onChanged: (value) => setState(() => _priceCategory = value ?? 'restaurant'))),
        const SizedBox(width: 10),
        Expanded(child: DropdownButtonFormField<int>(value: _priceLevel, decoration: InputDecoration(labelText: l10n.minPriceLevel), items: [
          for (var level = 1; level <= 4; level++) DropdownMenuItem(value: level, child: Text('$level / 4')),
        ], onChanged: (value) => setState(() => _priceLevel = value ?? 2))),
      ]),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: _busy ? null : _scan, icon: const Icon(Icons.camera_alt_outlined), label: Text(l10n.scanPrice)),
      if (_priceTry != null) Padding(padding: const EdgeInsetsDirectional.only(top: 12), child: Card(child: Padding(padding: const EdgeInsetsDirectional.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Read ${_priceTry!.toStringAsFixed(2)} TRY${scannedConverted == null ? '' : ' ≈ ${scannedConverted.toStringAsFixed(2)} $_currency'} · ${_confidence ?? 'unknown'} confidence.'),
        if (_priceAssessment?['expectedRangeTry'] is Map<String,dynamic>) Padding(padding: const EdgeInsetsDirectional.only(top:8), child: Text('Reference: ${(_priceAssessment!['expectedRangeTry'] as Map<String,dynamic>)['min']}–${(_priceAssessment!['expectedRangeTry'] as Map<String,dynamic>)['max']} TRY · ${_priceAssessment?['verdict'] ?? 'unavailable'}')),
        Text('This is a rough category and price-level heuristic, not a live market quote.', style: Theme.of(context).textTheme.bodySmall),
      ])))),
      if (_error != null) Padding(padding: const EdgeInsetsDirectional.only(top: 12), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
      if (_busy) const Padding(padding: EdgeInsetsDirectional.only(top: 14), child: LinearProgressIndicator()),
    ]));
  }
}
