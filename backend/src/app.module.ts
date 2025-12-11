import { Module, MiddlewareConsumer, RequestMethod, NestModule } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { HealthController } from './health.controller';
import { HealthService } from './health.service';
import { TenantModule } from './tenant/tenant.module';
import { UserModule } from './user/user.module';
import { AuthModule } from './auth/auth.module';
import { TenantMiddleware } from './tenant/tenant.middleware';
import { CustomerModule } from './customer/customer.module';
import { ItemModule } from './item/item.module';
import { TransactionModule } from './transaction/transaction.module';

@Module({
    imports: [
        TypeOrmModule.forRoot(
            process.env.DATABASE_URL
                ? {
                    type: 'postgres',
                    url: process.env.DATABASE_URL,
                    autoLoadEntities: true,
                    synchronize: true, // Keep true for this dev stage
                    ssl: {
                        rejectUnauthorized: false, // Required for some Cloud SQL connections depending on mode, or safe default
                    },
                }
                : {
                    type: 'postgres',
                    host: 'localhost',
                    port: 5433,
                    username: 'admin',
                    password: 'password',
                    database: 'pawnshop_db',
                    autoLoadEntities: true,
                    synchronize: true,
                },
        ),
        TenantModule,
        UserModule,
        AuthModule,
        CustomerModule,
        ItemModule,
        TransactionModule,
    ],
    controllers: [AppController, HealthController],
    providers: [AppService, HealthService],
})
export class AppModule implements NestModule {
    configure(consumer: MiddlewareConsumer) {
        consumer
            .apply(TenantMiddleware)
            .forRoutes({ path: '*', method: RequestMethod.ALL });
    }
}
