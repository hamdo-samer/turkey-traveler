import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import 'ai_landmark_service.dart';
final aiLandmarkServiceProvider = Provider((ref) => AiLandmarkService(ApiClient.instance.dio));
