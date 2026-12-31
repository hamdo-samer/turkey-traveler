import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../data/auth_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;
  Future<void> _signOut() async {
    setState(() => _busy = true);
    try { await ref.read(authControllerProvider.notifier).logout(); if (mounted) context.go('/'); }
    catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()))); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider);
    if (user == null) return Scaffold(appBar: AppBar(title: Text(l10n.profile)), body: Center(child: FilledButton(onPressed: () => context.go('/login'), child: Text(l10n.signIn))));
    return Scaffold(appBar: AppBar(title: Text(l10n.profile)), body: ListView(padding: const EdgeInsetsDirectional.all(20), children: [
      CircleAvatar(radius: 38, backgroundColor: const Color(0xFFD8ECE5), child: Text(user.name.isEmpty ? 'T' : user.name[0].toUpperCase(), style: Theme.of(context).textTheme.headlineSmall)),
      const SizedBox(height: 12), Center(child: Text(user.name, style: Theme.of(context).textTheme.headlineSmall)),
      const SizedBox(height: 16), Card(child: Column(children: [
        ListTile(leading: const Icon(Icons.email_outlined), title: Text(l10n.email), subtitle: Text(user.email)),
        ListTile(leading: const Icon(Icons.flag_outlined), title: Text(l10n.nationality), subtitle: Text(user.nationality)),
        ListTile(leading: const Icon(Icons.language_rounded), title: Text(l10n.translator), subtitle: Text(user.preferredLanguage.toUpperCase())),
      ])),
      const SizedBox(height: 10), ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: Text(l10n.privacyPolicy), onTap: () => context.push('/privacy')),
      ListTile(leading: const Icon(Icons.article_outlined), title: Text(l10n.terms), onTap: () => context.push('/terms')),
      const SizedBox(height: 18), OutlinedButton.icon(onPressed: _busy ? null : _signOut, icon: const Icon(Icons.logout_rounded), label: Text(_busy ? l10n.loading : l10n.signOut)),
    ]));
  }
}
