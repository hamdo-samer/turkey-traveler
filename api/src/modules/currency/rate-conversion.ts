export function convertFromTry(ratesPerTry: Record<string, number>, base: string, target: string, amount: number): number {
  const sourceRate = ratesPerTry[base.toUpperCase()];
  const targetRate = ratesPerTry[target.toUpperCase()];
  if (!Number.isFinite(amount) || !sourceRate || !targetRate) throw new Error('Currency or amount is invalid');
  return amount / sourceRate * targetRate;
}
