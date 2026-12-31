import { GatewayTimeoutException, Injectable, ServiceUnavailableException, UnprocessableEntityException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AiLandmarkDto } from './types.js';

@Injectable()
export class AiService {
  constructor(private readonly config: ConfigService) {}
  private get model() { return this.config.get('GEMINI_MODEL', 'gemini-3.8-flash'); }
  private get apiKey() {
    if (this.config.get('AI_ENABLED', 'false') !== 'true') throw new ServiceUnavailableException('AI service is disabled');
    const key = this.config.get('GEMINI_API_KEY', '');
    if (!key || key.includes('YOUR_')) throw new ServiceUnavailableException('AI service is not configured');
    return key;
  }
  private async gemini(parts: Record<string, unknown>[], responseSchema?: Record<string, unknown>) {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(this.model)}:generateContent?key=${encodeURIComponent(this.apiKey)}`;
    let response: Response;
    try {
      response = await fetch(url, { method: 'POST', signal: AbortSignal.timeout(25_000),
        headers: { 'content-type': 'application/json' }, body: JSON.stringify({ contents: [{ role: 'user', parts }],
          generationConfig: { responseMimeType: 'application/json', ...(responseSchema ? { responseSchema } : {}) } }) });
    } catch { throw new GatewayTimeoutException('AI provider timed out'); }
    if (!response.ok) throw new ServiceUnavailableException('AI provider request failed');
    const payload = await response.json() as { candidates?: { content?: { parts?: { text?: string }[] } }[] };
    const text = payload.candidates?.[0]?.content?.parts?.map(p => p.text ?? '').join('').trim();
    if (!text) throw new UnprocessableEntityException('AI provider returned an empty response');
    return text;
  }
  async landmark(input: { imageBase64: string; language: string; lat?: number; lng?: number }): Promise<AiLandmarkDto> {
    const prompt = `Identify the most likely landmark shown. The user is in Turkey and the requested language is ${input.language}. GPS (if available): ${input.lat ?? 'unknown'}, ${input.lng ?? 'unknown'}. Return valid JSON only, grounded in visible evidence. Use null/uncertain wording if identification is not reliable. Required keys: name, historical_summary, visiting_tips, nearby_recommendations (exactly 3 strings). All prose must be in ${input.language}.`;
    const raw = await this.gemini([{ text: prompt }, { inlineData: { mimeType: 'image/jpeg', data: input.imageBase64 } }], {
      type: 'OBJECT', required: ['name','historical_summary','visiting_tips','nearby_recommendations'], properties: {
        name: { type: 'STRING' }, historical_summary: { type: 'STRING' }, visiting_tips: { type: 'STRING' },
        nearby_recommendations: { type: 'ARRAY', minItems: 3, maxItems: 3, items: { type: 'STRING' } },
      },
    });
    try {
      const result = JSON.parse(raw) as Record<string, unknown>;
      if (typeof result.name !== 'string' || typeof result.historical_summary !== 'string' || typeof result.visiting_tips !== 'string' ||
          !Array.isArray(result.nearby_recommendations) || result.nearby_recommendations.length !== 3 || result.nearby_recommendations.some(x => typeof x !== 'string')) throw new Error('shape');
      return { name: result.name as string, historical_summary: result.historical_summary as string,
        visiting_tips: result.visiting_tips as string, nearby_recommendations: result.nearby_recommendations as string[] };
    } catch { throw new UnprocessableEntityException('AI response did not match the required landmark structure'); }
  }
  async translate(text: string, sourceLanguage: string, targetLanguage: string) {
    const raw = await this.gemini([{ text: `Translate from ${sourceLanguage} to ${targetLanguage}. Preserve meaning and return JSON only with a single string key translatedText. Text: ${JSON.stringify(text)}` }], {
      type: 'OBJECT', required: ['translatedText'], properties: { translatedText: { type: 'STRING' } },
    });
    try {
      const result = JSON.parse(raw) as { translatedText?: unknown };
      if (typeof result.translatedText !== 'string') throw new Error('shape');
      return result.translatedText;
    } catch { throw new UnprocessableEntityException('Translation response was invalid'); }
  }
  async readPrice(imageBase64: string) {
    const raw = await this.gemini([{ text: 'Read all visible prices from this Turkish product label or menu. Return JSON only as {"amount": number|null, "currency":"TRY", "confidence":"low"|"medium"|"high"}. Do not guess when digits are unclear.' },
      { inlineData: { mimeType: 'image/jpeg', data: imageBase64 } }], { type: 'OBJECT', required: ['amount','currency','confidence'], properties: {
        amount: { type: 'NUMBER', nullable: true }, currency: { type: 'STRING' }, confidence: { type: 'STRING', enum: ['low','medium','high'] } } });
    try {
      const result = JSON.parse(raw) as { amount?: unknown; currency?: unknown; confidence?: unknown };
      if ((result.amount !== null && (typeof result.amount !== 'number' || !Number.isFinite(result.amount) || result.amount < 0)) ||
          result.currency !== 'TRY' || !['low','medium','high'].includes(String(result.confidence))) throw new Error('shape');
      return result as { amount: number | null; currency: string; confidence: string };
    } catch { throw new UnprocessableEntityException('Price reader response was invalid'); }
  }
}
