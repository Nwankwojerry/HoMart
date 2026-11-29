const ngnFormatter = new Intl.NumberFormat("en-NG", {
  style: "currency",
  currency: "NGN",
  maximumFractionDigits: 2,
});

export function formatNaira(amount: number): string {
  if (!Number.isFinite(amount)) {
    throw new TypeError("Amount must be a finite number.");
  }

  return ngnFormatter.format(amount);
}
