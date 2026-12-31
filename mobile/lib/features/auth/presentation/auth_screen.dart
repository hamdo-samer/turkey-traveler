import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../data/auth_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override ConsumerState<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nationality = TextEditingController(text: 'US');
  final _phone = TextEditingController();
  bool _signup = false, _consent = false, _busy = false;
  String _language = 'en';
  @override void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); _nationality.dispose(); _phone.dispose(); super.dispose(); }
  Future<void> _submit() async {
    if (!_form.currentState!.validate() || (_signup && !_consent)) return;
    setState(() => _busy = true);
    try {
      if (_signup) {
        await ref.read(authControllerProvider.notifier).signup(name:_name.text.trim(),email:_email.text.trim(),password:_password.text,
          nationality:_nationality.text.trim().toUpperCase(),language:_language,consent:_consent,phone:_phone.text.trim());
      } else { await ref.read(authControllerProvider.notifier).login(_email.text.trim(),_password.text); }
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ',''))));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(_signup ? 'Create account' : 'Sign in')),
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsetsDirectional.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460), child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.travel_explore_rounded, size: 56, color: Color(0xFF176E5D)), const SizedBox(height: 18),
        Text(_signup ? 'Create your traveler profile' : 'Welcome back', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        if (_signup) ...[
          TextFormField(controller:_name, decoration: const InputDecoration(labelText:'Name'), validator:(v)=>v==null||v.trim().length<2?'Enter your name':null),
          const SizedBox(height: 12),
        ],
        TextFormField(controller:_email, keyboardType:TextInputType.emailAddress, decoration:const InputDecoration(labelText:'Email'),
          validator:(v)=>v==null||!v.contains('@')?'Enter a valid email':null), const SizedBox(height:12),
        TextFormField(controller:_password, obscureText:true, decoration:const InputDecoration(labelText:'Password'),
          validator:(v)=>v==null||v.length<12?'Use at least 12 characters':null),
        if (_signup) ...[
          const SizedBox(height:12), TextFormField(controller:_nationality, maxLength:2, decoration:const InputDecoration(labelText:'Nationality code (e.g. US)')),
          TextFormField(controller:_phone, keyboardType:TextInputType.phone, decoration:InputDecoration(labelText:AppLocalizations.of(context)!.phone)),
          DropdownButtonFormField<String>(value:_language, decoration:const InputDecoration(labelText:'Preferred language'),
            items: const [DropdownMenuItem(value:'ar',child:Text('العربية')),DropdownMenuItem(value:'en',child:Text('English')),
              DropdownMenuItem(value:'ru',child:Text('Русский')),DropdownMenuItem(value:'de',child:Text('Deutsch')),
              DropdownMenuItem(value:'fa',child:Text('فارسی')),DropdownMenuItem(value:'zh',child:Text('中文')),
              DropdownMenuItem(value:'es',child:Text('Español')),DropdownMenuItem(value:'fr',child:Text('Français'))],
            onChanged:(value)=>setState(()=>_language=value??'en')),
          CheckboxListTile(value:_consent, onChanged:(value)=>setState(()=>_consent=value??false), contentPadding:EdgeInsets.zero,
            controlAffinity:ListTileControlAffinity.leading, title:const Text('I agree to the Privacy Policy and data processing terms.'),
            subtitle:TextButton(onPressed:()=>context.push('/privacy'), child:const Text('Read privacy policy'))),
        ],
        const SizedBox(height:18), FilledButton(onPressed:_busy?null:_submit, child:_busy?const CircularProgressIndicator():Text(_signup?'Create account':'Sign in')),
        TextButton(onPressed:()=>setState(()=>_signup=!_signup), child:Text(_signup?'Already have an account? Sign in':'New here? Create an account')),
        TextButton(onPressed:()=>context.push('/privacy'), child:const Text('Privacy policy')),
        TextButton(onPressed:()=>context.push('/terms'), child:const Text('Terms of service')),
      ])))))));
}
