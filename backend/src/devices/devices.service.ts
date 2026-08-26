import {
  Injectable,
  BadRequestException,
  NotFoundException,
  Logger,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import {
  PrismaService,
  CodeState,
  DeviceState,
} from '../prisma/prisma.service';
import { CreateActivationCodeDto } from '../auth/dto/create-activation-code.dto';
import { BindDeviceDto } from '../auth/dto/bind-device.dto';

@Injectable()
export class DevicesService {
  private readonly logger = new Logger(DevicesService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async createActivationCode(dto: CreateActivationCodeDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: dto.user_id },
    });

    if (!user) {
      throw new NotFoundException(`User with ID ${dto.user_id} not found`);
    }

    // Generate a 6-digit random code
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000); // 24 hours expiry

    const savedCode = await this.prisma.activationCode.create({
      data: {
        user_id: user.id,
        code,
        code_state: CodeState.Generated,
        expires_at: expiresAt,
      },
    });

    this.logger.log(`Activation code generated for user ${user.id}: ${code}`);

    return {
      id: savedCode.id,
      user_id: savedCode.user_id,
      code: savedCode.code,
      code_state: savedCode.code_state,
      expires_at: savedCode.expires_at,
    };
  }

  async bindDevice(dto: BindDeviceDto) {
    const { code, device_identifier, device_fingerprint } = dto;

    const activationCode = await this.prisma.activationCode.findFirst({
      where: { code: code.trim() },
      include: {
        user: {
          include: {
            student: {
              include: {
                delegates: true,
              },
            },
            teacher: true,
          },
        },
      },
    });

    if (!activationCode) {
      throw new BadRequestException('رمز التفعيل غير صحيح أو غير موجود');
    }

    if (
      activationCode.code_state !== CodeState.Generated &&
      activationCode.code_state !== CodeState.Sent
    ) {
      throw new BadRequestException(
        `رمز التفعيل تم استخدامه مسبقاً أو غير متاح (${activationCode.code_state})`,
      );
    }

    if (new Date() > new Date(activationCode.expires_at)) {
      await this.prisma.activationCode.update({
        where: { id: activationCode.id },
        data: { code_state: CodeState.Expired },
      });
      throw new BadRequestException('انتهت صلاحية رمز التفعيل الأكاديمي');
    }

    // Mark activation code as USED
    await this.prisma.activationCode.update({
      where: { id: activationCode.id },
      data: {
        code_state: CodeState.Used,
        used_at: new Date(),
      },
    });

    // Upsert device bound to user
    const savedDevice = await this.prisma.device.upsert({
      where: { device_identifier },
      create: {
        user_id: activationCode.user_id,
        device_identifier,
        device_fingerprint,
        device_state: DeviceState.Bound,
        bound_at: new Date(),
      },
      update: {
        user_id: activationCode.user_id,
        device_fingerprint,
        device_state: DeviceState.Bound,
        bound_at: new Date(),
      },
    });

    const user = activationCode.user;
    const isDelegate = (user.student?.delegates && user.student.delegates.some(d => d.is_active)) || false;

    // Generate JWT access & refresh tokens
    const payload = {
      sub: user.id,
      username: user.username,
      role: user.role,
      account_state: user.account_state,
    };

    const accessToken = this.jwtService.sign(payload, { expiresIn: '15m' });
    const refreshToken = this.jwtService.sign(payload, { expiresIn: '7d' });

    this.logger.log(
      `Device ${device_identifier} successfully bound to user ${user.username} (${user.role})`,
    );

    return {
      statusCode: 200,
      message: 'تم تفعيل وربط الجهاز بنجاح',
      data: {
        user_id: user.id,
        username: user.username,
        full_name: user.full_name,
        role: user.role,
        is_delegate: isDelegate,
        teacher_type: user.teacher?.teacher_type || null,
        student_number: user.student?.student_number || null,
        device_id: savedDevice.id,
        device_state: savedDevice.device_state,
        access_token: accessToken,
        refresh_token: refreshToken,
        bound_at: savedDevice.bound_at,
      },
    };
  }
}
