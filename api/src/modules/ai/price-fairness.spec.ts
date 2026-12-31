import { assessPrice } from './price-fairness.js';

describe('assessPrice', () => {
  it('marks a quote well above the heuristic reference range', () => {
    expect(assessPrice(3000, 'restaurant', 2).verdict).toBe('above_reference');
  });
  it('does not assess a price without the selected category and price level', () => {
    expect(assessPrice(200, undefined, undefined).verdict).toBe('unavailable');
  });
});
