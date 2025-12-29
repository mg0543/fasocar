// src/carpool/dto/create-carpool.dto.ts

export class CreateCarpoolDto {
  driverId: string;
  driverPhone: string;
  departureLocation: string;
  arrivalLocation: string;
  departureTime: Date;
  totalSeats: number;
  availableSeats: number;
  pricePerSeat: number;
}
