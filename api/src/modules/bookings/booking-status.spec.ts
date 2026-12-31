import { canTransitionBooking, requireBookingTransition } from './booking-status.js';
describe('booking status transitions', () => {
  it('permits pending to confirmed or cancelled', () => {
    expect(canTransitionBooking('pending','confirmed')).toBe(true);
    expect(canTransitionBooking('pending','cancelled')).toBe(true);
  });
  it('does not permit a cancelled booking to be reopened', () => {
    expect(canTransitionBooking('cancelled','confirmed')).toBe(false);
    expect(() => requireBookingTransition('cancelled','confirmed')).toThrow();
  });
});
