import { createHmac } from 'node:crypto';
import { afterEach, describe, expect, it } from '@jest/globals';
import { ConfigService } from '@nestjs/config';
import type { PrismaService } from '../../prisma/prisma.service.js';
import { PaymentsService } from './payments.service.js';

const secret = 'test-iyzico-secret';
const callback = {
  conversationData: 'opaque-bank-data',
  conversationId: 'conversation-123',
  mdStatus: '1',
  paymentId: 'payment-456',
  status: 'success',
};

function signedCallback(overrides: Partial<typeof callback> = {}) {
  const payload = { ...callback, ...overrides };
  const signature = createHmac('sha256', secret)
    .update([payload.conversationData, payload.conversationId, payload.mdStatus, payload.paymentId, payload.status].join(':'))
    .digest('hex');
  return { ...payload, signature };
}

describe('PaymentsService iyzico callback signature', () => {
  const config = {
    get: (key: string, fallback = '') => key === 'IYZICO_API_KEY' ? 'test-key' : key === 'IYZICO_SECRET_KEY' ? secret : fallback,
  } as unknown as ConfigService;
  const service = new PaymentsService({} as PrismaService, config);

  it('accepts a callback with a valid HMAC signature', async () => {
    await expect(service.callback(signedCallback())).resolves.toEqual({
      received: true,
      message: 'Callback signature verified.',
    });
  });

  it('rejects a callback whose signed status was changed', async () => {
    const payload = signedCallback();
    await expect(service.callback({ ...payload, status: 'failure' })).rejects.toThrow('Invalid iyzico callback signature');
  });

  describe('successful provider response signatures', () => {
    const originalFetch = global.fetch;
    afterEach(() => { global.fetch = originalFetch; });
    const iyzico = (service as unknown as { iyzico(path: string, body: Record<string, unknown>): Promise<unknown> }).iyzico.bind(service);

    it('accepts a correctly signed 3DS initialization response', async () => {
      const result = { status: 'success', paymentId: 'payment-456', conversationId: 'conversation-123' };
      const signature = createHmac('sha256', secret).update(`${result.paymentId}:${result.conversationId}`).digest('hex');
      global.fetch = (async () => new Response(JSON.stringify({ ...result, signature }), { status: 200 })) as typeof fetch;
      await expect(iyzico('/payment/3dsecure/initialize', {})).resolves.toMatchObject(result);
    });

    it('rejects a tampered successful payment response', async () => {
      global.fetch = (async () => new Response(JSON.stringify({
        status: 'success', paymentId: 'payment-456', conversationId: 'conversation-123', signature: '0'.repeat(64),
      }), { status: 200 })) as typeof fetch;
      await expect(iyzico('/payment/3dsecure/initialize', {})).rejects.toThrow('Payment provider response signature validation failed');
    });
  });
});
