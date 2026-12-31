import { Injectable, NotFoundException } from '@nestjs/common';
const languages = ['ar','en','ru','de','fa','zh','es','fr'];
@Injectable()
export class OfflineService {
  cities() { return ['Istanbul','Antalya','Cappadocia','Trabzon']; }
  pack(city: string, landmarks: Record<string, unknown>[]) {
    const normalized = city.toLowerCase();
    if (!this.cities().some(c => c.toLowerCase() === normalized)) throw new NotFoundException('City pack not available');
    const phrases = [
      { tr: 'Merhaba', en: 'Hello', ar: 'مرحبا', ru: 'Здравствуйте', de: 'Hallo', fa: 'سلام', zh: '你好', es: 'Hola', fr: 'Bonjour' },
      { tr: 'Teşekkür ederim', en: 'Thank you', ar: 'شكراً', ru: 'Спасибо', de: 'Danke', fa: 'ممنونم', zh: '谢谢', es: 'Gracias', fr: 'Merci' },
      { tr: 'Yardım edin, lütfen', en: 'Please help me', ar: 'الرجاء مساعدتي', ru: 'Помогите, пожалуйста', de: 'Bitte helfen Sie mir', fa: 'لطفاً کمکم کنید', zh: '请帮帮我', es: 'Ayúdeme, por favor', fr: 'Aidez-moi, s’il vous plaît' },
    ];
    return { city: this.cities().find(c => c.toLowerCase() === normalized), languageCodes: languages,
      emergencyNumbers: { police: '155', ambulance: '112', general: '112' }, landmarks,
      basicPhrases: phrases, generatedAt: new Date().toISOString(),
      mapTileRegionAvailable: true, mapTileRegionId: `turkey-traveler-${normalized}` };
  }
}
