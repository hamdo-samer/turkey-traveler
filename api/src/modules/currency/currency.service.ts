import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
type RatePayload = { result: string; base_code: string; time_last_update_utc: string; rates: Record<string, number> };
@Injectable()
export class CurrencyService {
  private cache?: { expires: number; value: RatePayload };
  constructor(private readonly config: ConfigService) {}
  async rates(base = 'USD') {
    const code = base.trim().toUpperCase();
    if (!/^[A-Z]{3}$/.test(code)) throw new ServiceUnavailableException('Use a three-letter currency code');
    if (!this.cache || this.cache.expires < Date.now()) {
      try {
        const response = await fetch(this.config.get('EXCHANGE_RATES_URL','https://open.er-api.com/v6/latest/TRY'), { signal: AbortSignal.timeout(10_000) });
        if (!response.ok) throw new Error('provider');
        const data = await response.json() as RatePayload;
        if (!data.rates || !data.rates.USD) throw new Error('schema');
        this.cache = { expires: Date.now() + 60 * 60 * 1000, value: data };
      } catch { throw new ServiceUnavailableException('Exchange rate provider is temporarily unavailable'); }
    }
    const rates = this.cache.value.rates;
    const basePerTry = rates[code];
    if (!basePerTry) throw new ServiceUnavailableException(`Exchange rate for ${code} is unavailable`);
    const converted = Object.fromEntries(Object.entries(rates).map(([currency, perTry]) => [currency, perTry / basePerTry]));
    return { base: code, quote: 'TRY', rates: { TRY: 1 / basePerTry }, allRates: converted,
      updatedAt: this.cache.value.time_last_update_utc, cachedForSeconds: 3600 };
  }
}
