import { Injectable, UnauthorizedException, BadRequestException } from '@nestjs/common';
import { LoginDto } from './login.dto';
import { UserService } from '../user/user.service';
import { TenantService } from '../tenant/tenant.service'; // Added
import { tenantContext } from '../tenant/tenant.context';
import * as bcrypt from 'bcrypt';

@Injectable()
export class AuthService {
    // Hardcoded Admin Credentials
    private readonly SystemAdmins: Record<string, string> = {
        'appmaster': 'P@r72golf',
        'appsquire': 'g@13nW%7'
    };

    constructor(
        private readonly userService: UserService,
        private readonly tenantService: TenantService // Injected
    ) { }

    async login(loginDto: LoginDto) {
        // 1. System Admin Login (No Shop Code or forced)
        if (!loginDto.shopCode) {
            const adminPass = this.SystemAdmins[loginDto.username];
            if (adminPass && adminPass === loginDto.password) {
                return {
                    status: 'success',
                    user: { username: loginDto.username, role: 'system_admin', name: 'System Admin' },
                    isAdmin: true
                };
            }
            throw new UnauthorizedException('Invalid credentials');
        }

        // Fetch Shop Name
        const tenant = await this.tenantService.findOneByShopId(loginDto.shopCode);
        const shopName = tenant ? tenant.name : null;

        // 2. Shop User Login (With Shop Code)
        // Run within Tenant Context
        return tenantContext.run(loginDto.shopCode, async () => {
            const user = await this.userService.findOneByUsername(loginDto.username);
            if (!user) {
                throw new UnauthorizedException('Invalid credentials');
            }

            const isMatch = await bcrypt.compare(loginDto.password, user.passwordHash);
            if (!isMatch) {
                throw new UnauthorizedException('Invalid credentials');
            }

            // Success
            const { passwordHash, ...safeUser } = user;
            return {
                status: 'success',
                user: safeUser,
                shopCode: loginDto.shopCode,
                shopName: shopName, // Returned
                isAdmin: user.role === 'admin'
            };
        });
    }
}
