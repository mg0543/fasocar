// src/common/pricing.util.ts

// Types de service visibles côté app
export enum ServiceType {
  MOTO = 'moto',           // Moto
  CAR_ECO = 'car_eco',     // Voiture "normale"
  CAR_CONFORT = 'car_confort', // Berline / plus confort
  CAR_LUXE = 'car_luxe',   // SUV / premium
}

type PricingRule = {
  base: number;   // Prix de prise en charge
  perKm: number;  // Prix par km
};

// Règles de prix (à ajuster selon ton marché)
const PRICING_RULES: Record<ServiceType, PricingRule> = {
  [ServiceType.MOTO]: {
    base: 200,
    perKm: 100,
  },
  [ServiceType.CAR_ECO]: {
    base: 400,
    perKm: 200,
  },
  [ServiceType.CAR_CONFORT]: {
    base: 600,
    perKm: 300,
  },
  [ServiceType.CAR_LUXE]: {
    base: 1000,
    perKm: 400,
  },
};

/**
 * Calcule le prix estimé en fonction :
 * - du type de service (moto / car_eco / car_confort / car_luxe)
 * - de la distance en km
 */
export function computeEstimatedPrice(
  serviceType: ServiceType,
  distanceKm: number,
): number {
  const rules = PRICING_RULES[serviceType] ?? PRICING_RULES[ServiceType.CAR_ECO];

  // On évite les distances négatives / zéro
  const dist = distanceKm > 0 ? distanceKm : 1;

  const raw = rules.base + rules.perKm * dist;

  // On arrondit au franc
  return Math.round(raw);
}
