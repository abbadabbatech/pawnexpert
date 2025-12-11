import { Controller, Post, Body, Get } from '@nestjs/common';
import { TenantService } from './tenant.service';
import { CreateTenantDto } from './create-tenant.dto';

@Controller('tenants')
export class TenantController {
    constructor(private readonly tenantService: TenantService) { }

    @Post()
    async createShop(@Body() createTenantDto: CreateTenantDto) {
        if (!createTenantDto.shopId || !createTenantDto.name) {
            return { error: 'shopId and name are required' };
        }
        const tenant = await this.tenantService.createShop(createTenantDto);
        return { status: 'success', tenant };
    }

    @Get()
    async findAll() {
        return this.tenantService.findAll();
    }
}
