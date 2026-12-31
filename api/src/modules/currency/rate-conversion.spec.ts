import { convertFromTry } from './rate-conversion.js';
describe('TRY exchange conversion', () => {
  it('converts through TRY without rounding away precision', () => {
    expect(convertFromTry({ TRY: 1, USD: 0.03, EUR: 0.028 }, 'USD', 'EUR', 100)).toBeCloseTo(93.3333,3);
  });
  it('rejects unsupported codes', () => { expect(() => convertFromTry({ TRY: 1 },'XYZ','TRY',1)).toThrow(); });
});
