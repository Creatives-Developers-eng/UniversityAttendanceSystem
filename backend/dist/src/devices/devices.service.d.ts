import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma/prisma.service';
import { CreateActivationCodeDto } from '../auth/dto/create-activation-code.dto';
import { BindDeviceDto } from '../auth/dto/bind-device.dto';
export declare class DevicesService {
    private readonly prisma;
    private readonly jwtService;
    private readonly logger;
    constructor(prisma: PrismaService, jwtService: JwtService);
    createActivationCode(dto: CreateActivationCodeDto): Promise<{
        id: string;
        user_id: string;
        code: string;
        code_state: import(".prisma/client").$Enums.CodeState;
        expires_at: Date;
    }>;
    bindDevice(dto: BindDeviceDto): Promise<{
        statusCode: number;
        message: string;
        data: {
            user_id: string;
            username: string;
            full_name: string;
            role: import(".prisma/client").$Enums.Role;
            is_delegate: boolean;
            teacher_type: import(".prisma/client").$Enums.TeacherType;
            student_number: string;
            device_id: string;
            device_state: import(".prisma/client").$Enums.DeviceState;
            access_token: string;
            refresh_token: string;
            bound_at: Date;
        };
    }>;
}
