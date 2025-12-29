// src/carpool/carpool.service.ts

import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
  import { Repository } from 'typeorm';
import { Carpool, CarpoolStatus } from './entities/carpool.entity';
import { CreateCarpoolDto } from './dto/create-carpool.dto';
import { UpdateCarpoolDto } from './dto/update-carpool.dto';

@Injectable()
export class CarpoolService {
  constructor(
    @InjectRepository(Carpool)
    private readonly carpoolRepo: Repository<Carpool>,
  ) {}

  // Créer un covoiturage
  async create(dto: CreateCarpoolDto): Promise<Carpool> {
    if (dto.availableSeats > dto.totalSeats) {
      throw new BadRequestException(
        'Le nombre de places disponibles ne peut pas dépasser le total',
      );
    }

    const carpool = this.carpoolRepo.create({
      ...dto,
      status: CarpoolStatus.SCHEDULED,
    });

    return this.carpoolRepo.save(carpool);
  }

  // Tous les covoiturages
  async findAll(): Promise<Carpool[]> {
    return this.carpoolRepo.find({
      order: { departureTime: 'ASC' },
    });
  }

  // Covoiturages disponibles à venir
  async findAvailable(): Promise<Carpool[]> {
    const now = new Date();

    return this.carpoolRepo
      .createQueryBuilder('carpool')
      .where('carpool.status = :status', {
        status: CarpoolStatus.SCHEDULED,
      })
      .andWhere('carpool.departureTime > :now', { now })
      .orderBy('carpool.departureTime', 'ASC')
      .getMany();
  }

  // Un covoiturage par ID
  async findOne(id: string): Promise<Carpool> {
    const carpool = await this.carpoolRepo.findOne({ where: { id } });
    if (!carpool) {
      throw new NotFoundException(
        `Covoiturage avec l'ID ${id} introuvable`,
      );
    }
    return carpool;
  }

  // Covoiturages d'un driver
  async findByDriver(driverId: string): Promise<Carpool[]> {
    return this.carpoolRepo.find({
      where: { driverId },
      order: { departureTime: 'DESC' },
    });
  }

  // Mettre à jour un covoiturage
  async update(id: string, dto: UpdateCarpoolDto): Promise<Carpool> {
    const carpool = await this.findOne(id);

    if (
      dto.availableSeats != null &&
      dto.totalSeats != null &&
      dto.availableSeats > dto.totalSeats
    ) {
      throw new BadRequestException(
        'Le nombre de places disponibles ne peut pas dépasser le total',
      );
    }

    Object.assign(carpool, dto);
    return this.carpoolRepo.save(carpool);
  }

  // Réserver des places
  async bookSeat(id: string, numberOfSeats = 1): Promise<Carpool> {
    const carpool = await this.findOne(id);

    if (carpool.status !== CarpoolStatus.SCHEDULED) {
      throw new BadRequestException(
        'Ce covoiturage ne peut plus être réservé',
      );
    }

    if (carpool.availableSeats < numberOfSeats) {
      throw new BadRequestException(
        'Pas assez de places disponibles',
      );
    }

    carpool.availableSeats -= numberOfSeats;
    return this.carpoolRepo.save(carpool);
  }

  // Annuler des places réservées
  async cancelBooking(
    id: string,
    numberOfSeats = 1,
  ): Promise<Carpool> {
    const carpool = await this.findOne(id);

    if (carpool.availableSeats + numberOfSeats > carpool.totalSeats) {
      throw new BadRequestException(
        "Erreur lors de l'annulation de la réservation",
      );
    }

    carpool.availableSeats += numberOfSeats;
    return this.carpoolRepo.save(carpool);
  }

  // Démarrer le covoiturage
  async startCarpool(id: string): Promise<Carpool> {
    const carpool = await this.findOne(id);

    if (carpool.status !== CarpoolStatus.SCHEDULED) {
      throw new BadRequestException(
        'Ce covoiturage ne peut pas être démarré',
      );
    }

    carpool.status = CarpoolStatus.IN_PROGRESS;
    return this.carpoolRepo.save(carpool);
  }

  // Terminer le covoiturage
  async completeCarpool(id: string): Promise<Carpool> {
    const carpool = await this.findOne(id);

    if (carpool.status !== CarpoolStatus.IN_PROGRESS) {
      throw new BadRequestException(
        'Ce covoiturage ne peut pas être terminé',
      );
    }

    carpool.status = CarpoolStatus.COMPLETED;
    return this.carpoolRepo.save(carpool);
  }

  // Annuler le covoiturage
  async cancelCarpool(id: string): Promise<Carpool> {
    const carpool = await this.findOne(id);

    if (carpool.status === CarpoolStatus.COMPLETED) {
      throw new BadRequestException(
        'Un covoiturage terminé ne peut pas être annulé',
      );
    }

    carpool.status = CarpoolStatus.CANCELLED;
    return this.carpoolRepo.save(carpool);
  }

  // Supprimer
  async remove(id: string): Promise<void> {
    const carpool = await this.findOne(id);
    await this.carpoolRepo.remove(carpool);
  }
}
