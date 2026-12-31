import { Body, Controller, Post } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AiService } from './ai.service.js';
import { assessPrice } from './price-fairness.js';
import { LandmarkDto, PriceScanDto, TranslateDto, TtsDto } from './ai.dto.js';
@Controller('ai')
export class AiController {
  constructor(private readonly ai: AiService, private readonly config: ConfigService) {}
  @Post('landmark') landmark(@Body() body: LandmarkDto) { return this.ai.landmark(body); }
  @Post('translate') async translate(@Body() body: TranslateDto) {
    const translatedText = await this.ai.translate(body.text, body.sourceLanguage, body.targetLanguage);
    return { translatedText };
  }
  @Post('price') async price(@Body() body: PriceScanDto) {
    const scan = await this.ai.readPrice(body.imageBase64);
    return { ...scan, priceAssessment: assessPrice(scan.amount, body.category as never, body.priceLevel) };
  }
  @Post('tts') async tts(@Body() body: TtsDto) {
    if (this.config.get('AI_ENABLED', 'false') !== 'true') return { audioBase64: null, mimeType: 'audio/mpeg', fallbackText: body.text, ttsConfigured: false };
    const key = this.config.get('GOOGLE_TTS_API_KEY', '');
    if (!key || key.includes('YOUR_')) {
      return { audioBase64: null, mimeType: 'audio/mpeg', fallbackText: body.text, ttsConfigured: false };
    }
    const locale = ({ ar:'ar-XA', en:'en-US', ru:'ru-RU', de:'de-DE', fa:'fa-IR', zh:'cmn-CN', es:'es-ES', fr:'fr-FR' } as Record<string,string>)[body.language];
    const response = await fetch(`https://texttospeech.googleapis.com/v1/text:synthesize?key=${encodeURIComponent(key)}`, {
      method: 'POST', signal: AbortSignal.timeout(20_000), headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ input: { text: body.text }, voice: { languageCode: locale, ssmlGender: 'NEUTRAL' }, audioConfig: { audioEncoding: 'MP3' } }),
    });
    if (!response.ok) return { audioBase64: null, mimeType: 'audio/mpeg', fallbackText: body.text, ttsConfigured: false };
    const payload = await response.json() as { audioContent?: string };
    return { audioBase64: payload.audioContent ?? null, mimeType: 'audio/mpeg', ttsConfigured: Boolean(payload.audioContent) };
  }
}
