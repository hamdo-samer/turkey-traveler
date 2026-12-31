double convertFromTry(double tryAmount, double tryPerUnit) {
  if (!tryAmount.isFinite || tryAmount < 0 || !tryPerUnit.isFinite || tryPerUnit <= 0) {
    throw ArgumentError('Amount and exchange rate must be valid positive numbers.');
  }
  return tryAmount / tryPerUnit;
}
