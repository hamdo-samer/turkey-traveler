export type PriceCategory = 'hotel' | 'restaurant' | 'activity' | 'landmark';
const referenceMidpointsTry: Record<PriceCategory, [number, number, number, number]> = {
  hotel: [800, 2000, 5500, 14000],
  restaurant: [100, 300, 750, 1800],
  activity: [150, 500, 1500, 4500],
  landmark: [0, 100, 350, 1000],
};

export function assessPrice(amountTry: number | null, category?: PriceCategory, priceLevel?: number) {
  if (amountTry === null || !Number.isFinite(amountTry) || !category || !priceLevel || priceLevel < 1 || priceLevel > 4) {
    return { verdict: 'unavailable' as const, expectedRangeTry: null };
  }
  const midpoint = referenceMidpointsTry[category][priceLevel - 1];
  const min = Math.round(midpoint * 0.5);
  const max = Math.round(midpoint * 2);
  const verdict = amountTry < min ? 'below_reference' : amountTry > max ? 'above_reference' : 'within_reference';
  return { verdict, expectedRangeTry: { min, max }, heuristic: true as const };
}
