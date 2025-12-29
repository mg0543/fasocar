// src/ride/ride.service.ts

import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Ride, RideStatus } from './entities/ride.entity';
import { CreateRideDto } from './dto/create-ride.dto';
import { UpdateRideDto } from './dto/update-ride.dto';
import {
  computeEstimatedPrice,
  ServiceType,
} from '../common/pricing.util';

@Injectable()
export class RideService {
  constructor(
    @InjectRepository(Ride)
    private readonly rideRepo: Repository<Ride>,
  ) {}

  /**
   * Création d’une course pour un PASSAGER donné
   * (l’ID vient du JWT, pas du body).
   */
  async createForPassenger(
    passengerId: string,
    dto: CreateRideDto,
  ): Promise<Ride> {
    // 1) Type de service (moto / eco / confort / luxe)
    const serviceType: ServiceType =
      dto.serviceType ?? ServiceType.CAR_ECO;

    // 2) Distance estimée en km (en attendant le vrai GPS)
    const distanceKm =
      typeof dto.distanceKm === 'number' && dto.distanceKm > 0
        ? dto.distanceKm
        : 5; // valeur par défaut (5 km)

    // 3) Prix estimé : soit celui envoyé, soit calculé
    const estimatedPrice =
      typeof dto.estimatedPrice === 'number' && dto.estimatedPrice >= 0
        ? dto.estimatedPrice
        : computeEstimatedPrice(serviceType, distanceKm);

    const ride = this.rideRepo.create({
      passengerId,
      passengerPhone: dto.passengerPhone ?? null,
      pickupLocation: dto.pickupLocation,
      dropoffLocation: dto.dropoffLocation,
      estimatedPrice,
      pickupLatitude: dto.pickupLatitude ?? null,
      pickupLongitude: dto.pickupLongitude ?? null,
      dropoffLatitude: dto.dropoffLatitude ?? null,
      dropoffLongitude: dto.dropoffLongitude ?? null,
      status: RideStatus.PENDING,
    });

    return this.rideRepo.save(ride);
  }

  // Toutes les courses
  async findAll(): Promise<Ride[]> {
    return this.rideRepo.find({
      order: { createdAt: 'DESC' },
    });
  }

  // Courses en attente
  async findPending(): Promise<Ride[]> {
    return this.rideRepo.find({
      where: { status: RideStatus.PENDING },
      order: { createdAt: 'ASC' },
    });
  }

  // Courses d'un passager
  async findByPassenger(passengerId: string): Promise<Ride[]> {
    return this.rideRepo.find({
      where: { passengerId },
      order: { createdAt: 'DESC' },
    });
  }

  // Courses d'un driver
  async findByDriver(driverId: string): Promise<Ride[]> {
    return this.rideRepo.find({
      where: { driverId },
      order: { createdAt: 'DESC' },
    });
  }

  // Une course par ID
  async findOne(id: string): Promise<Ride> {
    const ride = await this.rideRepo.findOne({ where: { id } });
    if (!ride) {
      throw new NotFoundException('Course introuvable');
    }
    return ride;
  }

  // Mise à jour générique (utile pour l’admin, pas pour le flux normal)
  async update(id: string, dto: UpdateRideDto): Promise<Ride> {
    const ride = await this.findOne(id);
    Object.assign(ride, dto);
    return this.rideRepo.save(ride);
  }

  // Suppression (admin)
  async remove(id: string): Promise<void> {
    const ride = await this.findOne(id);
    await this.rideRepo.remove(ride);
  }

  // Un driver accepte la course
  async acceptRide(
    id: string,
    driverId: string,
    driverPhone: string,
  ): Promise<Ride> {
    const ride = await this.findOne(id);

    if (ride.status !== RideStatus.PENDING) {
      throw new BadRequestException('Cette course ne peut plus être acceptée');
    }

    ride.status = RideStatus.ACCEPTED;
    ride.driverId = driverId;
    ride.driverPhone = driverPhone;
    ride.acceptedAt = new Date();

    return this.rideRepo.save(ride);
  }

  // Démarrer la course
  async startRide(id: string): Promise<Ride> {
    const ride = await this.findOne(id);

    if (ride.status !== RideStatus.ACCEPTED) {
      throw new BadRequestException(
        "Cette course ne peut pas être démarrée (elle doit être acceptée d'abord)",
      );
    }

    ride.status = RideStatus.IN_PROGRESS;
    ride.startedAt = new Date();

    return this.rideRepo.save(ride);
  }

  // Terminer la course
  async completeRide(id: string, finalPrice?: number): Promise<Ride> {
    const ride = await this.findOne(id);

    if (ride.status !== RideStatus.IN_PROGRESS) {
      throw new BadRequestException(
        "Cette course ne peut pas être terminée (elle doit être en cours)",
      );
    }

    ride.status = RideStatus.COMPLETED;
    if (typeof finalPrice === 'number') {
      ride.finalPrice = finalPrice;
    }
    ride.completedAt = new Date();

    return this.rideRepo.save(ride);
  }

  // Annuler la course
  async cancelRide(id: string): Promise<Ride> {
    const ride = await this.findOne(id);

    if (
      ride.status === RideStatus.COMPLETED ||
      ride.status === RideStatus.CANCELLED
    ) {
      throw new BadRequestException(
        'Cette course ne peut plus être annulée (déjà terminée ou déjà annulée)',
      );
    }

    ride.status = RideStatus.CANCELLED;
    return this.rideRepo.save(ride);
  }

  // Noter la course
  async rateRide(
    id: string,
    rating: number,
    comment?: string,
  ): Promise<Ride> {
    const ride = await this.findOne(id);

    if (ride.status !== RideStatus.COMPLETED) {
      throw new BadRequestException(
        "Vous ne pouvez noter qu'une course terminée",
      );
    }

    ride.rating = rating;
    if (typeof comment === 'string') {
      ride.comment = comment;
    }

    return this.rideRepo.save(ride);
  }
}
