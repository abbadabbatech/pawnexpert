import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, Repository } from 'typeorm';
import { Tenant } from './tenant.entity';
import { CreateTenantDto } from './create-tenant.dto';

@Injectable()
export class TenantService {
    constructor(
        private readonly dataSource: DataSource,
        @InjectRepository(Tenant)
        private readonly tenantRepository: Repository<Tenant>,
    ) { }

    async createShop(createTenantDto: CreateTenantDto): Promise<Tenant> {
        const { shopId } = createTenantDto;
        const schemaName = `shop_${shopId}`;

        // 1. Save to Catalog (public schema)
        const tenant = this.tenantRepository.create(createTenantDto);
        await this.tenantRepository.save(tenant);

        // 2. Create Schema
        const queryRunner = this.dataSource.createQueryRunner();
        await queryRunner.connect();
        try {
            await queryRunner.query(`CREATE SCHEMA IF NOT EXISTS "${schemaName}"`);
            console.log(`Schema "${schemaName}" created for shop "${shopId}".`);

            // 3. Create Users Table (Manual Migration for MVP)
            await queryRunner.query(`
                CREATE TABLE IF NOT EXISTS "${schemaName}"."users" (
                    "id" uuid NOT NULL DEFAULT public.uuid_generate_v4(),
                    "username" character varying NOT NULL,
                    "passwordHash" character varying NOT NULL,
                    "name" character varying NOT NULL,
                    "role" character varying NOT NULL DEFAULT 'employee',
                    "createdAt" TIMESTAMP NOT NULL DEFAULT now(),
                    "updatedAt" TIMESTAMP NOT NULL DEFAULT now(),
                    CONSTRAINT "UQ_${schemaName}_users_username" UNIQUE ("username"),
                    CONSTRAINT "PK_${schemaName}_users_id" PRIMARY KEY ("id")
                )
            `);
            console.log(`Table "users" created in schema "${schemaName}".`);
        } finally {
            await queryRunner.release();
        }

        return tenant;
    }

    async findAll(): Promise<Tenant[]> {
        return this.tenantRepository.find();
    }

    async findOneByShopId(shopId: string): Promise<Tenant | null> {
        return this.tenantRepository.findOneBy({ shopId });
    }

    async listSchemas(): Promise<string[]> {
        const queryRunner = this.dataSource.createQueryRunner();
        await queryRunner.connect();
        try {
            const result = await queryRunner.query(
                `SELECT schema_name FROM information_schema.schemata WHERE schema_name LIKE 'shop_%'`
            );
            return result.map((r: any) => r.schema_name);
        } finally {
            await queryRunner.release();
        }
    }
}
