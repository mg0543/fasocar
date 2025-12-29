// src/auth/jwt-payload.interface.ts
export interface JwtPayload {
  sub: string;   // id utilisateur
  email: string;
  phone: string;
  role: string;
  iat?: number;
  exp?: number;
}
