import { ConflictException, Injectable, UnauthorizedException, UnprocessableEntityException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService, JwtSignOptions } from '@nestjs/jwt';
import { compare, hash } from 'bcryptjs';
import { createHash } from 'node:crypto';
import { PrismaService } from '../../prisma/prisma.service.js';
import { LoginDto, SignupDto } from './auth.dto.js';

@Injectable()
export class AuthService {
  constructor(private readonly db: PrismaService, private readonly jwt: JwtService, private readonly config: ConfigService<Record<string, string>>) {}
  private digest(token: string) { return createHash('sha256').update(token).digest('hex'); }
  async register(dto: SignupDto) {
    if (!dto.consent) throw new UnprocessableEntityException('Privacy consent is required');
    const passwordHash = await hash(dto.password, 12);
    try {
      const user = await this.db.user.create({ data: { name: dto.name.trim(), email: dto.email.toLowerCase(), passwordHash,
        preferredLanguage: dto.preferredLanguage, nationality: dto.nationality, phone: dto.phone,
        consentedAt: new Date() } });
      return this.issue(user);
    } catch (error) {
      if (typeof error === 'object' && error !== null && 'code' in error && error.code === 'P2002') throw new ConflictException('Email already registered');
      throw error;
    }
  }
  async login(dto: LoginDto) {
    const user = await this.db.user.findUnique({ where: { email: dto.email.toLowerCase() } });
    if (!user || !(await compare(dto.password, user.passwordHash))) throw new UnauthorizedException('Email or password is incorrect');
    return this.issue(user);
  }
  async refresh(refreshToken: string) {
    let claims: { sub: string; typ: string };
    try { claims = await this.jwt.verifyAsync(refreshToken, { secret: this.config.getOrThrow('JWT_REFRESH_SECRET') }); }
    catch { throw new UnauthorizedException('Invalid refresh token'); }
    if (claims.typ !== 'refresh') throw new UnauthorizedException('Invalid refresh token');
    const user = await this.db.user.findUnique({ where: { id: claims.sub } });
    if (!user?.refreshTokenHash || user.refreshTokenHash !== this.digest(refreshToken)) throw new UnauthorizedException('Refresh token was revoked');
    return this.issue(user);
  }
  async profile(id: string) {
    return this.db.user.findUniqueOrThrow({ where: { id }, select: { id: true, name: true, email: true,
      preferredLanguage: true, nationality: true, phone: true, createdAt: true } });
  }
  async logout(id: string) {
    await this.db.user.update({ where: { id }, data: { refreshTokenHash: null } });
    return { loggedOut: true };
  }
  private async issue(user: { id: string; email: string; name: string; preferredLanguage: string; nationality: string }) {
    const accessSecret = this.config.getOrThrow<string>('JWT_ACCESS_SECRET');
    const refreshSecret = this.config.getOrThrow<string>('JWT_REFRESH_SECRET');
    if (accessSecret.length < 32 || refreshSecret.length < 32 || accessSecret === refreshSecret) throw new Error('JWT secrets must be distinct random values of at least 32 characters');
    const accessExpiresIn = this.config.get('JWT_ACCESS_TTL', '15m') as JwtSignOptions['expiresIn'];
    const refreshExpiresIn = this.config.get('JWT_REFRESH_TTL', '30d') as JwtSignOptions['expiresIn'];
    const accessToken = await this.jwt.signAsync({ sub: user.id, email: user.email }, { secret: accessSecret, expiresIn: accessExpiresIn });
    const refreshToken = await this.jwt.signAsync({ sub: user.id, typ: 'refresh' }, { secret: refreshSecret, expiresIn: refreshExpiresIn });
    await this.db.user.update({ where: { id: user.id }, data: { refreshTokenHash: this.digest(refreshToken) } });
    return { user: { id: user.id, name: user.name, email: user.email, preferredLanguage: user.preferredLanguage, nationality: user.nationality }, accessToken, refreshToken };
  }
}
