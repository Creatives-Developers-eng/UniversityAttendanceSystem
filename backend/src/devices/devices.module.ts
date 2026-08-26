import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { DevicesService } from './devices.service';
import { DevicesController } from './devices.controller';
import { PrismaModule } from '../prisma/prisma.module';

import { BackendBeaconService } from './beacon.service';

@Module({
  imports: [
    PrismaModule,
    JwtModule.registerAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (configService: ConfigService) => ({
        secret:
          configService.get<string>('jwt.secret') ||
          'super_secret_jwt_key_placeholder',
        signOptions: {
          expiresIn: '15m',
        },
      }),
    }),
  ],
  controllers: [DevicesController],
  providers: [DevicesService, BackendBeaconService],
  exports: [DevicesService, BackendBeaconService],
})
export class DevicesModule {}
