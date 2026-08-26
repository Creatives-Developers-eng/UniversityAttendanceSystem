import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class UsersService {
  private readonly logger = new Logger(UsersService.name);

  constructor(private readonly prisma: PrismaService) {}

  async findAll(role?: string) {
    const where: any = {};
    if (role) {
      where.role = role.toUpperCase();
    }

    return this.prisma.user.findMany({
      where,
      include: {
        student: {
          include: {
            department: true,
            delegates: true,
          },
        },
        teacher: {
          include: {
            department: true,
          },
        },
        devices: true,
      },
      orderBy: { created_at: 'asc' },
    });
  }

  async findById(id: string) {
    const user = await this.prisma.user.findUnique({
      where: { id },
      include: {
        student: {
          include: {
            department: true,
            delegates: true,
          },
        },
        teacher: {
          include: {
            department: true,
          },
        },
        devices: true,
      },
    });

    if (!user) {
      throw new NotFoundException(`User with ID ${id} not found`);
    }

    return user;
  }
}
