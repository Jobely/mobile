/// Montant en unités mineures (centimes) et devise ISO 4217.
/// Les montants viennent toujours du backend, jamais de constantes client.
class Money {
  const Money({required this.minorUnits, required this.currency});

  final int minorUnits;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);
}
