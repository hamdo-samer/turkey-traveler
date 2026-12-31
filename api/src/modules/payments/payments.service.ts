import { BadRequestException, ForbiddenException, Injectable, NotFoundException, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHmac, randomUUID, timingSafeEqual } from 'node:crypto';
import { PrismaService } from '../../prisma/prisma.service.js';
import { IyzicoCallbackDto, ProxyPaymentDto } from './payment.dto.js';

type IyzicoResponse = { status?: string; paymentId?: string; paymentStatus?: string; threeDSHtmlContent?: string;
  errorCode?: string; errorMessage?: string; systemTime?: number; signature?: string; [key: string]: unknown };
@Injectable()
export class PaymentsService {
  constructor(private readonly db: PrismaService, private readonly config: ConfigService) {}
  private async credentials() {
    const apiKey = this.config.get('IYZICO_API_KEY', '');
    const secret = this.config.get('IYZICO_SECRET_KEY', '');
    if (!apiKey || !secret || apiKey.includes('YOUR_') || secret.includes('YOUR_')) throw new ServiceUnavailableException('Payment provider is not configured');
    return { apiKey, secret, base: this.config.get('IYZICO_BASE_URL', 'https://sandbox-api.iyzipay.com').replace(/\/$/, '') };
  }
  private async iyzico(path: string, body: Record<string, unknown>): Promise<IyzicoResponse> {
    const { apiKey, secret, base } = await this.credentials();
    const randomKey = `${Date.now()}${randomUUID().replaceAll('-', '')}`;
    const bodyText = JSON.stringify(body);
    const signature = createHmac('sha256', secret).update(`${randomKey}${path}${bodyText}`).digest('hex');
    const auth = Buffer.from(`apiKey:${apiKey}&randomKey:${randomKey}&signature:${signature}`).toString('base64');
    const response = await fetch(`${base}${path}`, { method: 'POST', signal: AbortSignal.timeout(25_000),
      headers: { Authorization: `IYZWSv2 ${auth}`, 'Content-Type': 'application/json', 'x-iyzi-rnd': randomKey }, body: bodyText });
    if (!response.ok) throw new ServiceUnavailableException('Payment provider request failed');
    const result = await response.json() as IyzicoResponse;
    const signedFields = path === '/payment/3dsecure/initialize'
      ? [result.paymentId, result.conversationId]
      : ['/payment/auth', '/payment/v2/3dsecure/auth'].includes(path)
        ? [result.paymentId, result.currency, result.basketId, result.conversationId, result.paidPrice, result.price]
        : null;
    if (result.status === 'success' && signedFields && !this.isValidSignature(secret, signedFields, result.signature)) {
      throw new ServiceUnavailableException('Payment provider response signature validation failed');
    }
    return result;
  }
  private signatureValue(value: unknown) {
    const text = String(value ?? '');
    return text.replace(/(\.\d*?[1-9])0+$/, '$1').replace(/\.0+$/, '');
  }
  private isValidSignature(secret: string, fields: unknown[], signature: string | undefined) {
    if (!signature || !/^[a-f\d]{64}$/i.test(signature)) return false;
    const expected = createHmac('sha256', secret).update(fields.map((field) => this.signatureValue(field)).join(':')).digest();
    const actual = Buffer.from(signature, 'hex');
    return actual.length === expected.length && timingSafeEqual(actual, expected);
  }
  async callback(input: IyzicoCallbackDto) {
    const { secret } = await this.credentials();
    const fields = [input.conversationData, input.conversationId, input.mdStatus, input.paymentId, input.status];
    if (!input.paymentId || !this.isValidSignature(secret, fields, input.signature)) {
      throw new BadRequestException('Invalid iyzico callback signature');
    }
    return { received: true, message: 'Callback signature verified.' };
  }
  private request(input: ProxyPaymentDto): Record<string, any> { return (input.request ?? input) as Record<string, any>; }
  private cardFrom(input: ProxyPaymentDto) {
    const request = this.request(input);
    const card = (request.card ?? request.paymentCard ?? {}) as Record<string, unknown>;
    const cardNumber = String(card.cardNumber ?? '').replace(/\s/g, '');
    const cvc = String(card.cvc ?? card.cvv ?? '');
    const holder = String(card.cardHolderName ?? card.holderName ?? '');
    const month = String(card.expireMonth ?? '');
    const year = String(card.expireYear ?? '');
    if (!/^\d{13,19}$/.test(cardNumber) || !/^\d{3,4}$/.test(cvc) || !/^\d{2}$/.test(month) || !/^\d{2,4}$/.test(year) || holder.trim().length < 2 || Number(month) < 1 || Number(month) > 12 || !this.luhn(cardNumber)) throw new BadRequestException('Invalid card details');
    return { cardHolderName: holder.trim(), cardNumber, expireMonth: month, expireYear: year.length === 2 ? `20${year}` : year, cvc, registerCard: 0 };
  }
  private luhn(number: string) { let sum = 0; let double = false; for (let i = number.length - 1; i >= 0; i--) { let n = Number(number[i]); if (double) { n *= 2; if (n > 9) n -= 9; } sum += n; double = !double; } return sum % 10 === 0; }
  private async bookingFor(userId: string, orderId: string) {
    const booking = await this.db.booking.findUnique({ where: { id: orderId }, include: { user: true, place: true } });
    if (!booking) throw new NotFoundException('Booking not found');
    if (booking.userId !== userId) throw new ForbiddenException();
    if (booking.status !== 'pending') throw new BadRequestException('Booking is not awaiting payment');
    return booking;
  }
  private payload(booking: NonNullable<Awaited<ReturnType<PaymentsService['bookingFor']>>>, card: Record<string, unknown>, buyerInput: Record<string, unknown> | undefined, route: string, ip: string) {
    const buyerName = String(buyerInput?.name ?? booking.user.name).trim().split(/\s+/);
    const basketItem = { id: booking.placeId, name: String(buyerInput?.itemName ?? 'Turkey Traveler booking'), category1: booking.bookingType, itemType: 'VIRTUAL', price: booking.totalPriceTry.toFixed(2) };
    return { locale: 'en', conversationId: randomUUID(), price: booking.totalPriceTry.toFixed(2), paidPrice: booking.totalPriceTry.toFixed(2),
      currency: 'TRY', installment: 1, paymentChannel: 'MOBILE', basketId: booking.id, paymentGroup: 'PRODUCT',
      ...(route === '3ds' ? { callbackUrl: this.config.get('IYZICO_CALLBACK_URL') } : {}), paymentCard: card,
      buyer: { id: booking.userId, name: buyerName[0] || 'Traveler', surname: buyerName.slice(1).join(' ') || 'Guest',
        email: booking.user.email, gsmNumber: String(buyerInput?.phone ?? booking.user.phone ?? '+905000000000'),
        identityNumber: String(buyerInput?.identityNumber ?? ''), registrationAddress: String(buyerInput?.address ?? ''),
        ip: ip.replace(/^::ffff:/, ''), city: String(buyerInput?.city ?? 'Istanbul'), country: 'Turkey', zipCode: String(buyerInput?.zipCode ?? '34000') },
      shippingAddress: { contactName: booking.user.name, city: 'Istanbul', country: 'Turkey', address: 'Digital ticket', zipCode: '34000' },
      billingAddress: { contactName: booking.user.name, city: 'Istanbul', country: 'Turkey', address: 'Digital ticket', zipCode: '34000' },
      basketItems: [basketItem] };
  }
  async create(userId: string, input: ProxyPaymentDto, threeDS = false, ip = '') {
    if (this.config.get('PAYMENTS_ENABLED', 'false') !== 'true') throw new ServiceUnavailableException('Payment processing is disabled');
    const request = this.request(input) as Record<string, any>;
    const orderId = String(request.orderId ?? request.basketId ?? '');
    const booking = await this.bookingFor(userId, orderId);
    const card = this.cardFrom(input);
    const payment = await this.db.payment.create({ data: { bookingId: booking.id, provider: 'iyzico', amount: booking.totalPriceTry, currency: 'TRY', status: 'pending' } });
    const path = threeDS ? '/payment/3dsecure/initialize' : '/payment/auth';
    try {
      const buyer = request.buyer as Record<string, unknown> | undefined;
      if (!buyer?.identityNumber || String(buyer.identityNumber).trim().length < 6 || !buyer?.phone || !buyer?.address || !ip) {
        throw new BadRequestException('Billing identity, phone, address and client IP are required');
      }
      const body = this.payload(booking, card, buyer, threeDS ? '3ds' : 'normal', ip);
      const result = await this.iyzico(path, body);
      const providerSucceeded = result.status === 'success' && (threeDS ? Boolean(result.threeDSHtmlContent) : (result.paymentStatus === 'SUCCESS' || Boolean(result.paymentId)));
      await this.db.payment.update({ where: { id: payment.id }, data: { iyzicoPaymentId: result.paymentId ?? null,
        status: providerSucceeded ? (threeDS ? 'pending' : 'success') : 'failed',
        rawResponse: { status: result.status ?? 'failure', paymentId: result.paymentId ?? null,
          paymentStatus: result.paymentStatus ?? null, systemTime: result.systemTime ?? null } } });
      if (providerSucceeded && !threeDS) await this.db.booking.update({ where: { id: booking.id }, data: { status: 'confirmed' } });
      if (!providerSucceeded) throw new BadRequestException(result.errorMessage ?? 'Payment was declined');
      return threeDS ? { status: result.status, transactionId: result.paymentId, paymentId: result.paymentId,
        htmlContent: result.threeDSHtmlContent, threeDSHtmlContent: result.threeDSHtmlContent } : {
        isSuccess: true, transactionId: result.paymentId, status: result.paymentStatus ?? 'SUCCESS' };
    } catch (error) {
      await this.db.payment.updateMany({ where: { id: payment.id, status: 'pending' }, data: { status: 'failed' } });
      throw error;
    }
  }
  async complete(userId: string, input: ProxyPaymentDto) {
    const transactionId = String(input.transactionId ?? input.request?.transactionId ?? '');
    if (!transactionId) throw new BadRequestException('Payment transaction id is required');
    const payment = await this.db.payment.findFirst({ where: { iyzicoPaymentId: transactionId }, include: { booking: { include: { user: true } } } });
    if (!payment) throw new NotFoundException('Payment transaction not found');
    if (payment.booking.userId !== userId) throw new ForbiddenException();
    if (payment.status === 'success') return { isSuccess: true, transactionId, status: 'SUCCESS' };
    const callback = (input.callbackData ?? input.request?.callbackData ?? {}) as IyzicoCallbackDto;
    if (callback.paymentId && callback.paymentId !== transactionId) throw new BadRequestException('Payment callback does not match');
    const { secret } = await this.credentials();
    if (!this.isValidSignature(secret,
      [callback.conversationData, callback.conversationId, callback.mdStatus, callback.paymentId, callback.status], callback.signature)) {
      throw new BadRequestException('Invalid iyzico callback signature');
    }
    if (callback.status !== 'success' || callback.mdStatus !== '1') {
      await this.db.payment.update({ where: { id: payment.id }, data: { status: 'failed' } });
      return { isSuccess: false, transactionId, status: 'FAILURE' };
    }
    const body = { locale: 'en', paymentId: transactionId, conversationId: callback.conversationId ?? payment.bookingId,
      paidPrice: payment.amount.toFixed(2), basketId: payment.bookingId,
      ...(callback.conversationData ? { conversationData: callback.conversationData } : {}),
      ...(callback.authCode ? { authCode: callback.authCode } : {}), ...(callback.hostReference ? { hostReference: callback.hostReference } : {}),
      ...(callback.mdStatus ? { mdStatus: Number(callback.mdStatus) } : {}), ...(callback.phase ? { phase: callback.phase } : {}) };
    const result = await this.iyzico('/payment/v2/3dsecure/auth', body);
    const success = result.status === 'success' && (result.paymentStatus === 'SUCCESS' || result.paymentStatus === 'SUCCESSFUL');
    await this.db.$transaction(async tx => {
      await tx.payment.update({ where: { id: payment.id }, data: { status: success ? 'success' : 'failed',
        rawResponse: { status: result.status ?? 'failure', paymentId: result.paymentId ?? transactionId, paymentStatus: result.paymentStatus ?? null } } });
      if (success) await tx.booking.update({ where: { id: payment.bookingId }, data: { status: 'confirmed' } });
    });
    return { isSuccess: success, transactionId, status: success ? 'SUCCESS' : 'FAILURE' };
  }
  async status(userId: string, transactionId: string) {
    const payment = await this.db.payment.findFirst({ where: { iyzicoPaymentId: transactionId }, include: { booking: true } });
    if (!payment) throw new NotFoundException('Payment not found');
    if (payment.booking.userId !== userId) throw new ForbiddenException();
    return { status: payment.status.toUpperCase(), transactionId };
  }
  async installments(input: ProxyPaymentDto) {
    const q = this.request(input) as Record<string, any>;
    const bin = String(q.binNumber ?? input.binNumber ?? '');
    const amount = Number(q.amount ?? input.amount);
    if (!/^\d{6,8}$/.test(bin) || !Number.isFinite(amount) || amount <= 0) throw new BadRequestException('BIN and amount are required');
    const result = await this.iyzico('/payment/iyzipos/installment', { locale: 'en', conversationId: randomUUID(), binNumber: bin, price: amount.toFixed(2) });
    return result;
  }
}
