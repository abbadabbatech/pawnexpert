import { Injectable, BadRequestException } from '@nestjs/common';
import { DataSource } from 'typeorm';
import { User } from './user.entity';
import { CreateUserDto } from './create-user.dto';
import { getTenantId } from '../tenant/tenant.context';
import * as bcrypt from 'bcrypt';

@Injectable()
export class UserService {
    constructor(private dataSource: DataSource) { }

    async create(createUserDto: CreateUserDto): Promise<User> {
        const tenantId = getTenantId();
        if (!tenantId) {
            throw new BadRequestException('Tenant context is missing (X-Tenant-ID header required)');
        }

        const queryRunner = this.dataSource.createQueryRunner();
        await queryRunner.connect();
        await queryRunner.startTransaction();

        try {
            // 1. Switch to Tenant Schema
            await queryRunner.query(`SET search_path TO ${tenantId}, public`);

            // 2. Get Repository for User (scoped to current transaction/connection)
            const userRepository = queryRunner.manager.getRepository(User);

            // 3. Hash Password
            const salt = await bcrypt.genSalt();
            const passwordHash = await bcrypt.hash(createUserDto.password, salt);

            // 4. Create User
            const user = userRepository.create({
                ...createUserDto,
                passwordHash,
            });

            const savedUser = await userRepository.save(user);

            await queryRunner.commitTransaction();
            return savedUser;
        } catch (err) {
            await queryRunner.rollbackTransaction();
            throw err;
        } finally {
            await queryRunner.release();
        }
    }

    async findAll(): Promise<User[]> {
        const tenantId = getTenantId();
        if (!tenantId) {
            throw new BadRequestException('Tenant context is missing');
        }

        const queryRunner = this.dataSource.createQueryRunner();
        await queryRunner.connect();

        try {
            await queryRunner.query(`SET search_path TO ${tenantId}, public`);
            const userRepository = queryRunner.manager.getRepository(User);
            return await userRepository.find();
        } finally {
            await queryRunner.release();
        }
    }

    async findOneByUsername(username: string): Promise<User | null> {
        const tenantId = getTenantId();
        if (!tenantId) {
            throw new BadRequestException('Tenant context is missing');
        }

        const queryRunner = this.dataSource.createQueryRunner();
        await queryRunner.connect();

        try {
            await queryRunner.query(`SET search_path TO ${tenantId}, public`);
            const userRepository = queryRunner.manager.getRepository(User);
            return await userRepository.createQueryBuilder('user')
                .addSelect('user.passwordHash')
                .where('user.username = :username', { username })
                .getOne();
        } finally {
            await queryRunner.release();
        }
    }
}
