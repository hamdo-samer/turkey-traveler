import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tr_payment_hub/tr_payment_hub_client.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/secure_store.dart';
import '../../auth/data/auth_providers.dart';
import '../../auth/data/auth_repository.dart';
import '../../explore/domain/place.dart';

class CardDetails {
  const CardDetails({required this.holder,required this.number,required this.month,required this.year,required this.cvc,
    required this.phone,required this.city,required this.address,required this.identityNumber});
  final String holder,number,month,year,cvc,phone,city,address,identityNumber;
}
abstract class PaymentGateway { Future<void> pay({required BuildContext context,required String bookingId,required double amount,
  required Place place,required AuthSession user,required CardDetails card}); }
class IyzicoProxyGateway implements PaymentGateway {
  @override Future<void> pay({required BuildContext context,required String bookingId,required double amount,
    required Place place,required AuthSession user,required CardDetails card}) async {
    final token=await SecureStore.accessToken();
    if(token==null)throw Exception('Sign in again to continue with payment.');
    final callback=const String.fromEnvironment('PAYMENT_CALLBACK_URL',defaultValue:'https://example.com/api/payment/iyzico/callback');
    if(callback.contains('example.com'))throw Exception('Set PAYMENT_CALLBACK_URL to the deployed API callback before enabling payments.');
    final ipResponse=await ApiClient.instance.dio.get<Map<String,dynamic>>('/payment/client-ip');
    final clientIp=ipResponse.data?['ip'];
    if(clientIp is! String || clientIp.isEmpty)throw Exception('The payment service could not verify the client network address.');
    final provider=TrPaymentHub.createProxy(baseUrl:'${AppConstants.apiBaseUrl}/payment',provider:ProviderType.iyzico,authToken:token);
    await provider.initializeWithProvider(ProviderType.iyzico);
    final buyerName=user.name.trim().split(RegExp(r'\s+'));
    final paymentRequest=PaymentRequest(orderId:bookingId,amount:amount,currency:Currency.tryLira,installment:1,use3DS:true,callbackUrl:callback,
      card:CardInfo(cardHolderName:card.holder,cardNumber:card.number.replaceAll(' ',''),expireMonth:card.month,
        expireYear:card.year,cvc:card.cvc),
      buyer:BuyerInfo(id:user.userId,name:buyerName.first,surname:buyerName.skip(1).join(' ').isEmpty?'Traveler':buyerName.skip(1).join(' '),
        email:user.email,phone:card.phone,ip:clientIp,city:card.city,country:'Turkey',address:card.address,identityNumber:card.identityNumber),
      basketItems:[BasketItem(id:place.id,name:place.title,category:place.category,price:amount,itemType:ItemType.virtual)]);
    try {
      final initialized=await provider.init3DSPayment(paymentRequest);
      if(!initialized.needsWebView||initialized.transactionId==null)throw Exception('The payment could not start. Check your card details.');
      if(!context.mounted)return;
      final web=await PaymentWebView.show(context:context,threeDSResult:initialized,callbackUrl:callback,
        theme:const PaymentWebViewTheme(appBarTitle:'Secure payment',loadingText:'Connecting to your bank…'));
      if(!web.isSuccess)throw Exception(web.isCancelled?'Payment was cancelled.':'Bank verification did not complete.');
      final complete=await provider.complete3DSPayment(initialized.transactionId!,callbackData:web.callbackData);
      if(!complete.isSuccess)throw Exception(complete.errorMessage??'Payment was not confirmed.');
    } finally { provider.dispose(); }
  }
}
final paymentGatewayProvider=Provider<PaymentGateway>((ref)=>IyzicoProxyGateway());
final bookingCheckoutProvider=Provider<BookingCheckoutService>((ref)=>BookingCheckoutService(ApiClient.instance.dio,ref.read(paymentGatewayProvider)));

class BookingCheckoutService {
  BookingCheckoutService(this._api,this._gateway,{Future<bool> Function()? isConnected}) : _isConnected = isConnected ?? _deviceIsConnected;
  final Dio _api;final PaymentGateway _gateway;final Future<bool> Function() _isConnected;
  static Future<bool> _deviceIsConnected() async => (await Connectivity().checkConnectivity()).any((s)=>s!=ConnectivityResult.none);
  Future<void> checkout({required BuildContext context,required Place place,required String type,required DateTime date,
    required int guests,required AuthSession user,required CardDetails card}) async {
    if(!await _isConnected())throw Exception('Payment is unavailable offline.');
    final bookingResponse=await _api.post<Map<String,dynamic>>('/bookings',data:{
      'placeId':place.id,'bookingType':type,'checkInDate':date.toIso8601String().substring(0,10),'guestsCount':guests,
    });
    final booking=bookingResponse.data!;
    final id=booking['id'] as String;
    final priceValue=booking['totalPriceTry'];
    final amount=priceValue is num?priceValue.toDouble():double.parse(priceValue.toString());
    await _gateway.pay(context:context,bookingId:id,amount:amount,place:place,user:user,card:card);
  }
}
