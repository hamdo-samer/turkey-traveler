export type BookingStatus = 'pending' | 'confirmed' | 'cancelled';
const transitions: Record<BookingStatus, readonly BookingStatus[]> = {
  pending: ['confirmed','cancelled'], confirmed: ['cancelled'], cancelled: [],
};
export function canTransitionBooking(from: BookingStatus, to: BookingStatus): boolean {
  return transitions[from].includes(to);
}
export function requireBookingTransition(from: BookingStatus, to: BookingStatus): void {
  if (!canTransitionBooking(from,to)) throw new Error(`Invalid booking status transition: ${from} -> ${to}`);
}
