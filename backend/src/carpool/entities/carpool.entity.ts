// src/carpool/entities/carpool.entity.ts

import {
  Entity,
  Column,
  PrimaryGeneratedColumn,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

export enum CarpoolStatus {
  SCHEDULED = 'scheduled',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed',
  CANCELLED = 'cancelled',
}

@Entity('carpools')
export class Carpool {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column()
  driverId: string;

  @Column()
  driverPhone: string;

  @Column()
  departureLocation: string;

  @Column()
  arrivalLocation: string;

  @Column({ type: 'timestamp' })
  departureTime: Date;

  @Column({ type: 'int' })
  totalSeats: number;

  @Column({ type: 'int' })
  availableSeats: number;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  pricePerSeat: number;

  @Column({
    type: 'enum',
    enum: CarpoolStatus,
    default: CarpoolStatus.SCHEDULED,
  })
  status: CarpoolStatus;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
