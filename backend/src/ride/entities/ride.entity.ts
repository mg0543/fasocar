// src/ride/entities/ride.entity.ts

import {
  Entity,
  Column,
  PrimaryGeneratedColumn,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { User } from '../../user/entities/user.entity';
import { Driver } from '../../driver/entities/driver.entity';

export enum RideStatus {
  PENDING = 'pending',
  ACCEPTED = 'accepted',
  IN_PROGRESS = 'in_progress',
  COMPLETED = 'completed',
  CANCELLED = 'cancelled',
}

@Entity('rides')
export class Ride {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => User, { nullable: false })
  @JoinColumn({ name: 'passengerId' })
  passenger: User;

  @Column({ type: 'uuid' })
  passengerId: string;

  @Column({ type: 'varchar', length: 32, nullable: true })
  passengerPhone: string | null;

  @ManyToOne(() => Driver, { nullable: true })
  @JoinColumn({ name: 'driverId' })
  driver: Driver | null;

  @Column({ type: 'uuid', nullable: true })
  driverId: string | null;

  @Column({ type: 'varchar', length: 32, nullable: true })
  driverPhone: string | null;

  @Column({ type: 'varchar', length: 255 })
  pickupLocation: string;

  @Column('decimal', { precision: 10, scale: 8, nullable: true })
  pickupLatitude: number | null;

  @Column('decimal', { precision: 11, scale: 8, nullable: true })
  pickupLongitude: number | null;

  @Column({ type: 'varchar', length: 255 })
  dropoffLocation: string;

  @Column('decimal', { precision: 10, scale: 8, nullable: true })
  dropoffLatitude: number | null;

  @Column('decimal', { precision: 11, scale: 8, nullable: true })
  dropoffLongitude: number | null;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  estimatedPrice: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  finalPrice: number | null;

  @Column({
    type: 'enum',
    enum: RideStatus,
    default: RideStatus.PENDING,
  })
  status: RideStatus;

  @Column({ type: 'int', nullable: true })
  rating: number | null;

  @Column({ type: 'text', nullable: true })
  comment: string | null;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  acceptedAt: Date | null;

  @Column({ type: 'timestamp', nullable: true })
  startedAt: Date | null;

  @Column({ type: 'timestamp', nullable: true })
  completedAt: Date | null;
}
