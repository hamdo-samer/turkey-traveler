import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/network/api_client.dart';
import '../data/translator_repository.dart';

final translatorRepositoryProvider = Provider((ref) => TranslatorRepository(ApiClient.instance));

class TranslatorScreen extends ConsumerStatefulWidget {
  const TranslatorScreen({super.key});
  @override ConsumerState<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends ConsumerState<TranslatorScreen> {
  final _speech = stt.SpeechToText();
  final _text = TextEditingController();
  final _languages = const {'tr':'Türkçe','en':'English','ar':'العربية','ru':'Русский','de':'Deutsch','fa':'فارسی','zh':'中文','es':'Español','fr':'Français'};
  String _source = 'en', _target = 'tr', _translated = '';
  bool _listening = false, _busy = false;
  String? _error;
  @override void dispose() { _text.dispose(); _speech.stop(); super.dispose(); }

  Future<void> _listen() async {
    if (_listening) { await _speech.stop(); if (mounted) setState(() => _listening = false); return; }
    try {
      final available = await _speech.initialize(onStatus: (status) { if (status == 'done' && mounted) setState(() => _listening = false); },
        onError: (error) { if (mounted) setState(() { _listening = false; _error = error.errorMsg; }); });
      if (!available) throw Exception('Speech recognition is not available on this device.');
      setState(() { _error = null; _listening = true; });
      await _speech.listen(localeId: _speechLocale(_source), onResult: (result) { _text.text = result.recognizedWords; });
    } catch (error) { if (mounted) setState(() { _listening = false; _error = error.toString().replaceFirst('Exception: ', ''); }); }
  }

  String _speechLocale(String language) => ({'tr':'tr-TR','en':'en-US','ar':'ar-SA','ru':'ru-RU','de':'de-DE','fa':'fa-IR','zh':'zh-CN','es':'es-ES','fr':'fr-FR'})[language] ?? 'en-US';
  Future<void> _translate() async {
    if (_text.text.trim().isEmpty) return;
    setState(() { _busy = true; _error = null; });
    try {
      final result = await ref.read(translatorRepositoryProvider).translate(text: _text.text.trim(), source: _source, target: _target);
      if (mounted) setState(() => _translated = result);
    } catch (error) { if (mounted) setState(() => _error = error.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(appBar: AppBar(title: Text(l10n.translator)), body: ListView(padding: const EdgeInsetsDirectional.all(20), children: [
      Row(children: [Expanded(child: DropdownButtonFormField<String>(value: _source, decoration: InputDecoration(labelText: l10n.sourceLanguage), items: _languages.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(), onChanged: (v) => setState(() => _source = v ?? 'en'))),
        IconButton(tooltip: 'Swap languages', onPressed: () => setState(() { final old = _source; _source = _target; _target = old; }), icon: const Icon(Icons.swap_horiz_rounded)),
        Expanded(child: DropdownButtonFormField<String>(value: _target, decoration: InputDecoration(labelText: l10n.targetLanguage), items: _languages.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(), onChanged: (v) => setState(() => _target = v ?? 'tr')))]),
      const SizedBox(height: 18), TextField(controller: _text, minLines: 4, maxLines: 7, decoration: InputDecoration(labelText: l10n.heardText, border: const OutlineInputBorder())),
      const SizedBox(height: 12), Row(children: [Expanded(child: OutlinedButton.icon(onPressed: _listen, icon: Icon(_listening ? Icons.stop_circle_outlined : Icons.mic_none_rounded), label: Text(_listening ? l10n.stopListening : l10n.startListening))), const SizedBox(width: 10), Expanded(child: FilledButton.icon(onPressed: _busy ? null : _translate, icon: _busy ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.translate_rounded), label: Text(l10n.translate)))]),
      if (_error != null) Padding(padding: const EdgeInsetsDirectional.only(top: 12), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
      if (_translated.isNotEmpty) Padding(padding: const EdgeInsetsDirectional.only(top: 20), child: Card(child: Padding(padding: const EdgeInsetsDirectional.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.translatedText, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 10), SelectableText(_translated, style: Theme.of(context).textTheme.bodyLarge)])))),
      const SizedBox(height: 18), Text('Voice recognition uses your device speech service. Translation is processed by the Turkey Traveler API.', style: Theme.of(context).textTheme.bodySmall),
    ]));
  }
}
