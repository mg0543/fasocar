// src/driver/entities/driver.entity.ts

import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

export enum DriverStatus {
  PENDING = 'pending',
  APPROVED = 'approved',
  SUSPENDED = 'suspended',
}

@Entity('drivers')
export class Driver {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'varchar', length: 100 })
  firstName: string;

  @Column({ type: 'varchar', length: 100 })
  lastName: string;

  @Column({ type: 'varchar', length: 180, unique: true })
  email: string;

  @Column({ type: 'varchar', length: 30, unique: true })
  phone: string;

  @Column({ type: 'varchar', length: 255 })
  password: string;

  // URL ou chemin de la photo de profil
  @Column({ type: 'varchar', length: 500, nullable: true })
  profilePicture: string | null;

  // Numéro de permis (très important : STRING, pas Object/any)
  @Column({ type: 'varchar', length: 100, nullable: true })
  licenseNumber: string | null;

  // Infos véhicule
  @Column({ type: 'varchar', length: 120, nullable: true })
  vehicleModel: string | null;

  @Column({ type: 'varchar', length: 60, nullable: true })
  vehiclePlate: string | null;

  @Column({ type: 'varchar', length: 60, nullable: true })
  vehicleColor: string | null;

  @Column({ type: 'int', default: 4 })
  vehicleCapacity: number;

  // Photo du véhicule
  @Column({ type: 'varchar', length: 500, nullable: true })
  vehiclePhoto: string | null;

  // Statut de validation
  @Column({
    type: 'enum',
    enum: DriverStatus,
    default: DriverStatus.PENDING,
  })
  status: DriverStatus;

  // Note moyenne
  @Column({ type: 'float', default: 5 })
  rating: number;

  // Nombre total de courses effectuées
  @Column({ type: 'int', default: 0 })
  totalRides: number;

  // Solde portefeuille (en XOF)
  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  walletBalance: string;

  // Est-ce qu’il est en ligne (disponible pour prendre des courses) ?
  @Column({ type: 'boolean', default: false })
  isAvailable: boolean;

  // Est-ce que le compte est actif ?
  @Column({ type: 'boolean', default: true })
  isActive: boolean;

  @CreateDateColumn({ type: 'timestamptz' })
  createdAt: Date;

  @UpdateDateColumn({ type: 'timestamptz' })
  updatedAt: Date;
}
