// src/driver/driver.service.ts

import {
  Injectable,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcryptjs';
import { Driver, DriverStatus } from './entities/driver.entity';
import { CreateDriverDto } from './dto/create-driver.dto';
import { UpdateDriverDto } from './dto/update-driver.dto';

@Injectable()
export class DriverService {
  constructor(
    @InjectRepository(Driver)
    private readonly driverRepo: Repository<Driver>,
  ) {}

  /**
   * Création d’un chauffeur (inscription driver)
   */
  async create(dto: CreateDriverDto): Promise<Driver> {
    // Vérif email unique
    const existingEmail = await this.driverRepo.findOne({
      where: { email: dto.email },
    });
    if (existingEmail) {
      throw new ConflictException('Cet email chauffeur est déjà utilisé');
    }

    // Vérif téléphone unique
    const existingPhone = await this.driverRepo.findOne({
      where: { phone: dto.phone },
    });
    if (existingPhone) {
      throw new ConflictException(
        'Ce numéro de téléphone chauffeur est déjà utilisé',
      );
    }

    // Hash du mot de passe
    const hashedPassword = await bcrypt.hash(dto.password, 10);

    const driver = this.driverRepo.create({
      ...dto,
      password: hashedPassword,
      status: DriverStatus.PENDING, // par défaut : en attente de validation
      isAvailable: false, // il sera dispo seulement après approval
      isActive: true,
      rating: 5,
      totalRides: 0,
      walletBalance: '0.00',
    });

    return this.driverRepo.save(driver);
  }

  /**
   * Liste complète des chauffeurs
   */
  async findAll(): Promise<Driver[]> {
    return this.driverRepo.find({
      order: { createdAt: 'DESC' },
    });
  }

  /**
   * Chauffeurs disponibles (APPROVED + isAvailable = true + isActive)
   */
  async findAvailable(): Promise<Driver[]> {
    return this.driverRepo.find({
      where: {
        status: DriverStatus.APPROVED,
        isAvailable: true,
        isActive: true,
      },
      order: { createdAt: 'DESC' },
    });
  }

  /**
   * Trouver un chauffeur par ID
   */
  async findOne(id: string): Promise<Driver> {
    const driver = await this.driverRepo.findOne({ where: { id } });
    if (!driver) {
      throw new NotFoundException('Chauffeur introuvable');
    }
    return driver;
  }

  /**
   * Trouver un chauffeur par téléphone (utile pour le login driver plus tard)
   */
  async findByPhone(phone: string): Promise<Driver | null> {
    return this.driverRepo.findOne({ where: { phone } });
  }

  /**
   * Mise à jour du profil chauffeur
   */
  async update(id: string, dto: UpdateDriverDto): Promise<Driver> {
    const driver = await this.findOne(id);

    // Email modifié → vérifier unicité
    if (dto.email && dto.email !== driver.email) {
      const existingEmail = await this.driverRepo.findOne({
        where: { email: dto.email },
      });
      if (existingEmail) {
        throw new ConflictException('Cet email chauffeur est déjà utilisé');
      }
    }

    // Téléphone modifié → vérifier unicité
    if (dto.phone && dto.phone !== driver.phone) {
      const existingPhone = await this.driverRepo.findOne({
        where: { phone: dto.phone },
      });
      if (existingPhone) {
        throw new ConflictException(
          'Ce numéro de téléphone chauffeur est déjà utilisé',
        );
      }
    }

    // Si le mot de passe est modifié → re-hash
    if (dto.password) {
      dto.password = await bcrypt.hash(dto.password, 10);
    }

    Object.assign(driver, dto);
    return this.driverRepo.save(driver);
  }

  /**
   * Suppression d’un chauffeur
   */
  async remove(id: string): Promise<void> {
    const driver = await this.findOne(id);
    await this.driverRepo.remove(driver);
  }

  /**
   * ADMIN : approuver un chauffeur (il passe en APPROVED + dispo)
   */
  async approveDriver(id: string): Promise<Driver> {
    const driver = await this.findOne(id);
    driver.status = DriverStatus.APPROVED;
    driver.isActive = true;
    driver.isAvailable = true;
    return this.driverRepo.save(driver);
  }

  /**
   * ADMIN : rejeter un chauffeur (on le marque comme SUSPENDED dans l'enum actuel)
   */
  async rejectDriver(id: string): Promise<Driver> {
    const driver = await this.findOne(id);
    // Si tu ajoutes plus tard DriverStatus.REJECTED dans l’entity,
    // tu pourras remplacer cette ligne.
    driver.status = DriverStatus.SUSPENDED;
    driver.isActive = false;
    driver.isAvailable = false;
    return this.driverRepo.save(driver);
  }

  /**
   * ADMIN : suspendre temporairement un chauffeur
   */
  async suspendDriver(id: string): Promise<Driver> {
    const driver = await this.findOne(id);
    driver.status = DriverStatus.SUSPENDED;
    driver.isActive = false;
    driver.isAvailable = false;
    return this.driverRepo.save(driver);
  }

  /**
   * Changer la disponibilité du driver (en ligne / hors ligne)
   */
  async setAvailability(id: string, available: boolean): Promise<Driver> {
    const driver = await this.findOne(id);

    // On ne rend disponible qu’un driver approuvé et actif
    if (!driver.isActive || driver.status !== DriverStatus.APPROVED) {
      driver.isAvailable = false;
      return this.driverRepo.save(driver);
    }

    driver.isAvailable = available;
    return this.driverRepo.save(driver);
  }

  /**
   * Toggle simple de la dispo (utilisé par le controller)
   */
  async toggleAvailability(id: string): Promise<Driver> {
    const driver = await this.findOne(id);
    const next = !driver.isAvailable;
    return this.setAvailability(id, next);
  }

  /**
   * Mettre à jour le solde du wallet chauffeur (après paiement, retrait, etc.)
   */
  async updateWalletBalance(id: string, amount: number): Promise<Driver> {
    const driver = await this.findOne(id);
    const current = Number(driver.walletBalance) || 0;
    driver.walletBalance = (current + amount).toFixed(2);
    return this.driverRepo.save(driver);
  }

  /**
   * À appeler après une course terminée pour mettre à jour ses stats
   */
  async incrementStatsAfterRide(id: string, rating?: number): Promise<Driver> {
    const driver = await this.findOne(id);

    driver.totalRides += 1;

    if (typeof rating === 'number' && rating > 0) {
      // moyenne simple : nouvelle note = (ancienne + nouvelle) / 2
      driver.rating = (driver.rating + rating) / 2;
    }

    return this.driverRepo.save(driver);
  }
}
