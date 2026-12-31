enum BookingStatus { pending, confirmed, cancelled }
bool canTransitionBooking(BookingStatus from,BookingStatus to)=>switch(from){
  BookingStatus.pending=>to==BookingStatus.confirmed||to==BookingStatus.cancelled,
  BookingStatus.confirmed=>to==BookingStatus.cancelled,
  BookingStatus.cancelled=>false,
};
