"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var DevicesService_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.DevicesService = void 0;
const common_1 = require("@nestjs/common");
const jwt_1 = require("@nestjs/jwt");
const prisma_service_1 = require("../prisma/prisma.service");
let DevicesService = DevicesService_1 = class DevicesService {
    constructor(prisma, jwtService) {
        this.prisma = prisma;
        this.jwtService = jwtService;
        this.logger = new common_1.Logger(DevicesService_1.name);
    }
    async createActivationCode(dto) {
        const user = await this.prisma.user.findUnique({
            where: { id: dto.user_id },
        });
        if (!user) {
            throw new common_1.NotFoundException(`User with ID ${dto.user_id} not found`);
        }
        const code = Math.floor(100000 + Math.random() * 900000).toString();
        const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000);
        const savedCode = await this.prisma.activationCode.create({
            data: {
                user_id: user.id,
                code,
                code_state: prisma_service_1.CodeState.Generated,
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
    async bindDevice(dto) {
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
            throw new common_1.BadRequestException('رمز التفعيل غير صحيح أو غير موجود');
        }
        if (activationCode.code_state !== prisma_service_1.CodeState.Generated &&
            activationCode.code_state !== prisma_service_1.CodeState.Sent) {
            throw new common_1.BadRequestException(`رمز التفعيل تم استخدامه مسبقاً أو غير متاح (${activationCode.code_state})`);
        }
        if (new Date() > new Date(activationCode.expires_at)) {
            await this.prisma.activationCode.update({
                where: { id: activationCode.id },
                data: { code_state: prisma_service_1.CodeState.Expired },
            });
            throw new common_1.BadRequestException('انتهت صلاحية رمز التفعيل الأكاديمي');
        }
        await this.prisma.activationCode.update({
            where: { id: activationCode.id },
            data: {
                code_state: prisma_service_1.CodeState.Used,
                used_at: new Date(),
            },
        });
        const savedDevice = await this.prisma.device.upsert({
            where: { device_identifier },
            create: {
                user_id: activationCode.user_id,
                device_identifier,
                device_fingerprint,
                device_state: prisma_service_1.DeviceState.Bound,
                bound_at: new Date(),
            },
            update: {
                user_id: activationCode.user_id,
                device_fingerprint,
                device_state: prisma_service_1.DeviceState.Bound,
                bound_at: new Date(),
            },
        });
        const user = activationCode.user;
        const isDelegate = (user.student?.delegates && user.student.delegates.some(d => d.is_active)) || false;
        const payload = {
            sub: user.id,
            username: user.username,
            role: user.role,
            account_state: user.account_state,
        };
        const accessToken = this.jwtService.sign(payload, { expiresIn: '15m' });
        const refreshToken = this.jwtService.sign(payload, { expiresIn: '7d' });
        this.logger.log(`Device ${device_identifier} successfully bound to user ${user.username} (${user.role})`);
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
};
exports.DevicesService = DevicesService;
exports.DevicesService = DevicesService = DevicesService_1 = __decorate([
    (0, common_1.Injectable)(),
    __metadata("design:paramtypes", [prisma_service_1.PrismaService,
        jwt_1.JwtService])
], DevicesService);
//# sourceMappingURL=devices.service.js.map