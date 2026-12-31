import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_providers.dart';
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});
  @override ConsumerState<BookingsScreen> createState()=>_BookingsScreenState();
}
class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  late Future<List<dynamic>> _future;
  Future<List<dynamic>> _load()async{final r=await ApiClient.instance.dio.get<List<dynamic>>('/bookings');return r.data??[];}
  @override void initState(){super.initState();_future=_load();}
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;
    if(ref.watch(authControllerProvider)==null)return Scaffold(appBar:AppBar(title:Text(l10n.bookings)),body:Center(child:Text('Sign in to view your bookings.')));
    return Scaffold(appBar:AppBar(title:Text(l10n.bookings)),body:RefreshIndicator(onRefresh:()async=>setState(()=>_future=_load()),child:FutureBuilder<List<dynamic>>(
      future:_future,builder:(context,snapshot){if(snapshot.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
        if(snapshot.hasError)return Center(child:Text(snapshot.error.toString()));final rows=snapshot.data??[];if(rows.isEmpty)return Center(child:Text('No bookings yet.'));
        return ListView.separated(padding:const EdgeInsetsDirectional.all(18),itemCount:rows.length,separatorBuilder:(_,_)=>const SizedBox(height:10),
          itemBuilder:(context,index){final row=rows[index] as Map<String,dynamic>;final place=row['place'] as Map<String,dynamic>?;
            return Card(child:ListTile(leading:const Icon(Icons.confirmation_number_outlined,color:Color(0xFF176E5D)),title:Text(place?['city'] as String? ?? 'Booking'),
              subtitle:Text('${row['bookingType']} • ${row['status']} • TRY ${row['totalPriceTry']}')));});
      })));
  }
}
