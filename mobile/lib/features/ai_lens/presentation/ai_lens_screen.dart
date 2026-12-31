import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/services/location_service.dart';
import '../data/ai_lens_providers.dart';
import '../domain/landmark_result.dart';
import 'landmark_result_card.dart';

class AiLensScreen extends ConsumerStatefulWidget {
  const AiLensScreen({super.key});
  @override ConsumerState<AiLensScreen> createState() => _AiLensScreenState();
}
class _AiLensScreenState extends ConsumerState<AiLensScreen> {
  final _picker = ImagePicker();
  final _audio = AudioPlayer();
  final _tts = FlutterTts();
  LandmarkResult? _result;
  XFile? _image;
  bool _loading=false, _playing=false;
  String? _error;
  @override void initState(){super.initState();_audio.onPlayerComplete.listen((_){if(mounted)setState(()=>_playing=false);});}
  @override void dispose(){ _audio.dispose(); _tts.stop(); super.dispose(); }
  Future<void> _capture() async {
    setState(()=>{_loading=true,_error=null,_result=null});
    try {
      final image = await _picker.pickImage(source:ImageSource.camera,imageQuality:88,maxWidth:1800,maxHeight:1800);
      if(image==null){if(mounted)setState(()=>_loading=false);return;}
      _image=image;
      final position = await LocationService().currentPosition();
      final result = await ref.read(aiLandmarkServiceProvider).identify(imageBytes:await image.readAsBytes(),
        language:Localizations.localeOf(context).languageCode,latitude:position?.latitude,longitude:position?.longitude);
      if(mounted)setState(()=>{_result=result,_loading=false});
    } catch(error) {
      if(mounted)setState(()=>{_error:error.toString().replaceFirst('Exception: ',''),_loading=false});
    }
  }
  Future<void> _play() async {
    if (_playing) {
      await _audio.stop();
      await _tts.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    final result=_result; if(result==null)return;
    final language=Localizations.localeOf(context).languageCode;
    try {
      final text='${result.name}. ${result.historicalSummary} ${result.visitingTips}';
      final audioBase64=await ref.read(aiLandmarkServiceProvider).audioGuide(text:text,language:language);
      if(!mounted)return;
      if(audioBase64!=null){setState(()=>_playing=true);await _audio.play(BytesSource(base64Decode(audioBase64)));}
      else {await _fallbackTts(text,language);}
    } catch (_) {
      if(!mounted)return;
      await _audio.stop();
      final text='${result.name}. ${result.historicalSummary}';
      await _fallbackTts(text,language);
    }
  }
  Future<void> _fallbackTts(String text,String language) async {
    if(!mounted)return;
    setState(()=>_playing=true);
    await _tts.setLanguage(_voiceLocale(language));
    await _tts.setCompletionHandler(() { if(mounted)setState(()=>_playing=false); });
    await _tts.speak(text);
  }
  String _voiceLocale(String language)=>({'ar':'ar-SA','en':'en-US','ru':'ru-RU','de':'de-DE','fa':'fa-IR','zh':'zh-CN','es':'es-ES','fr':'fr-FR'})[language]??'en-US';
  @override Widget build(BuildContext context) {
    final l10n=AppLocalizations.of(context)!;
    return Scaffold(appBar:AppBar(title:Text(l10n.lens)),body:ListView(padding:const EdgeInsetsDirectional.all(20),children:[
      Container(height:260,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(begin:AlignmentDirectional.topStart,end:AlignmentDirectional.bottomEnd,
        colors:[Color(0xFFDBEAE3),Color(0xFFD2B18E)])),child:_image==null?Column(mainAxisAlignment:MainAxisAlignment.center,children:[
          const Icon(Icons.account_balance_rounded,size:68,color:Color(0xFF176E5D)),const SizedBox(height:10),Text(l10n.cameraHint),
        ]):ClipRRect(borderRadius:BorderRadius.circular(24),child:Image.file(File(_image!.path),fit:BoxFit.cover))),
      const SizedBox(height:18),FilledButton.icon(onPressed:_loading?null:_capture,icon:const Icon(Icons.camera_alt_outlined),label:Text(l10n.takePhoto)),
      if(_loading)const Padding(padding:EdgeInsetsDirectional.only(top:28),child:Center(child:CircularProgressIndicator())),
      if(_error!=null)Padding(padding:const EdgeInsetsDirectional.only(top:16),child:Text(_error!,style:const TextStyle(color:Colors.red))),
      if(_result!=null)Padding(padding:const EdgeInsetsDirectional.only(top:18),child:LandmarkResultCard(result:_result!,isPlaying:_playing,onPlayAudio:_play)),
    ]));
  }
}
