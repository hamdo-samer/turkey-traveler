import { afterEach, describe, expect, it, jest } from '@jest/globals';
import { ConfigService } from '@nestjs/config';
import { AiService } from './ai.service.js';
describe('AiService', () => {
  const oldFetch = global.fetch;
  afterEach(() => { global.fetch = oldFetch; jest.restoreAllMocks(); });
  it('parses a structured landmark answer from a mocked provider response', async () => {
    const fetch = jest.fn<() => Promise<Pick<Response, "ok" | "json">>>().mockResolvedValue({ ok: true, json: async () => ({ candidates: [{ content: { parts: [{ text: JSON.stringify({ name: 'Hagia Sophia', historical_summary: 'A landmark.', visiting_tips: 'Check hours.', nearby_recommendations: ['Blue Mosque','Cistern','Topkapi'] }) }] } }] }) });
    global.fetch = fetch as unknown as typeof global.fetch;
    const config = { get: (key: string, fallback?: string) => key === 'GEMINI_API_KEY' ? 'test-key' : key === 'AI_ENABLED' ? 'true' : fallback } as ConfigService;
    const service = new AiService(config);
    const result = await service.landmark({ imageBase64: 'YWJj', language: 'en', lat: 41, lng: 29 });
    expect(result.name).toBe('Hagia Sophia');
    expect(result.nearby_recommendations).toHaveLength(3);
    expect(fetch).toHaveBeenCalledTimes(1);
  });
  it('rejects malformed JSON shape', async () => {
    global.fetch = jest.fn<() => Promise<Pick<Response, "ok" | "json">>>().mockResolvedValue({ ok: true, json: async () => ({ candidates: [{ content: { parts: [{ text: '{"name":"unknown"}' }] } }] }) }) as unknown as typeof global.fetch;
    const config = { get: (key: string, fallback?: string) => key === 'GEMINI_API_KEY' ? 'test-key' : key === 'AI_ENABLED' ? 'true' : fallback } as ConfigService;
    await expect(new AiService(config).landmark({ imageBase64:'YWJj', language:'en' })).rejects.toThrow();
  });
});
