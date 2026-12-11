/// Every reason an order can be refused, with a user-facing message.
enum OrderRejection {
  emptyQuantity('Enter a quantity'),
  invalidQuantity('Quantity must be a whole number'),
  fractionalQuantity('Fractional shares are not allowed'),
  nonPositiveQuantity('Quantity must be at least 1'),
  quantityTooLarge('Maximum ${OrderLimits.maxQuantity} shares per order'),
  insufficientBalance('Insufficient balance for this order'),
  insufficientHoldings('You cannot sell more than you hold'),
  unknownSymbol('This stock is not tradable'),
  persistenceFailed('Could not save the order. Please try again.');

  const OrderRejection(this.message);
  final String message;
}

abstract final class OrderLimits {
  static const int maxQuantity = 100000;
}
