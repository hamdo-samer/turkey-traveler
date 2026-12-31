import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../auth/data/auth_providers.dart';
import '../../explore/domain/place.dart';
import '../data/booking_checkout_service.dart';
class BookingFlowScreen extends ConsumerStatefulWidget {
  const BookingFlowScreen({super.key,required this.place});
  final Place place;
  @override ConsumerState<BookingFlowScreen> createState()=>_BookingFlowScreenState();
}
class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  final _form=GlobalKey<FormState>();
  final _holder=TextEditingController(),_number=TextEditingController(),_month=TextEditingController(),_year=TextEditingController(),_cvc=TextEditingController();
  final _phone=TextEditingController(),_city=TextEditingController(text:'Istanbul'),_address=TextEditingController(),_identity=TextEditingController();
  DateTime _date=DateTime.now().add(const Duration(days:1));int _guests=1;bool _busy=false;
  @override void dispose(){for(final controller in [_holder,_number,_month,_year,_cvc,_phone,_city,_address,_identity]){controller.dispose();}super.dispose();}
  Future<void> _submit() async {
    final user=ref.read(authControllerProvider);
    if(user==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Sign in to continue.')));return;}
    if(!_form.currentState!.validate())return;
    setState(()=>_busy=true);
    try {
      await ref.read(bookingCheckoutProvider).checkout(context:context,place:widget.place,type:widget.place.category=='hotel'?'hotel':widget.place.category=='restaurant'?'table':'ticket',
        date:_date,guests:_guests,user:user,card:CardDetails(holder:_holder.text.trim(),number:_number.text,month:_month.text.padLeft(2,'0'),year:_year.text,
          cvc:_cvc.text,phone:_phone.text.trim(),city:_city.text.trim(),address:_address.text.trim(),identityNumber:_identity.text.trim()));
      if(mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Payment confirmed. Your booking is ready.')));Navigator.of(context).pop();}
    }catch(error){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(error.toString().replaceFirst('Exception: ',''))));}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Future<void> _chooseDate() async {
    final date=await showDatePicker(context:context,initialDate:_date,firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:365)));
    if(date!=null)setState(()=>_date=date);
  }
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;final user=ref.watch(authControllerProvider);
    return Scaffold(appBar:AppBar(title:Text(l10n.bookNow)),body:Form(key:_form,child:ListView(padding:const EdgeInsetsDirectional.all(20),children:[
      Text(widget.place.title,style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:16),
      OutlinedButton.icon(onPressed:_chooseDate,icon:const Icon(Icons.calendar_month_rounded),label:Text('${l10n.selectDate}: ${_date.year}-${_date.month.toString().padLeft(2,'0')}-${_date.day.toString().padLeft(2,'0')}')),
      const SizedBox(height:12),DropdownButtonFormField<int>(value:_guests,decoration:InputDecoration(labelText:l10n.guests),items:List.generate(8,(i)=>DropdownMenuItem(value:i+1,child:Text('${i+1}'))),
        onChanged:(value)=>setState(()=>_guests=value??1)),
      const SizedBox(height:20),Text('Secure card payment',style:Theme.of(context).textTheme.titleLarge),
      TextFormField(controller:_holder,decoration:const InputDecoration(labelText:'Cardholder name'),validator:(v)=>v==null||v.trim().length<2?'Enter the name on the card':null),
      const SizedBox(height:10),TextFormField(controller:_number,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Card number'),validator:(v)=>v==null||v.replaceAll(' ','').length<13?'Enter a valid card number':null),
      const SizedBox(height:10),Row(children:[Expanded(child:TextFormField(controller:_month,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'MM'),validator:(v)=>v==null||v.isEmpty?'Required':null)),
        const SizedBox(width:10),Expanded(child:TextFormField(controller:_year,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'YYYY'),validator:(v)=>v==null||v.length<2?'Required':null)),
        const SizedBox(width:10),Expanded(child:TextFormField(controller:_cvc,keyboardType:TextInputType.number,obscureText:true,decoration:const InputDecoration(labelText:'CVC'),validator:(v)=>v==null||v.length<3?'Required':null))]),
      const SizedBox(height:10),TextFormField(controller:_phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number'),validator:(v)=>v==null||v.trim().length<8?'Enter a phone number':null),
      const SizedBox(height:10),TextFormField(controller:_city,decoration:const InputDecoration(labelText:'Billing city'),validator:(v)=>v==null||v.isEmpty?'Required':null),
      const SizedBox(height:10),TextFormField(controller:_address,decoration:const InputDecoration(labelText:'Billing address'),validator:(v)=>v==null||v.trim().length<5?'Enter a billing address':null),
      const SizedBox(height:10),TextFormField(controller:_identity,decoration:const InputDecoration(labelText:'Passport / identity number'),validator:(v)=>v==null||v.trim().length<6?'Enter your passport or identity number':null),
      if(user==null)Padding(padding:const EdgeInsetsDirectional.only(top:12),child:Text('Sign in is required before you can pay.',style:TextStyle(color:Theme.of(context).colorScheme.error))),
      const SizedBox(height:18),FilledButton(onPressed:_busy?null:_submit,child:_busy?const CircularProgressIndicator():Text(l10n.createBooking)),
      const SizedBox(height:8),Text('Your bank may request 3D Secure verification. Card data is sent over HTTPS to the API and is not saved by this app.',style:Theme.of(context).textTheme.bodySmall),
    ])));
  }
}
