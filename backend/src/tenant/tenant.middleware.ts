import { Injectable, NestMiddleware } from '@nestjs/common';
import { Request, Response, NextFunction } from 'express';
import { tenantContext } from './tenant.context';

@Injectable()
export class TenantMiddleware implements NestMiddleware {
    use(req: Request, res: Response, next: NextFunction) {
        const tenantId = req.headers['x-tenant-id'] as string;
        if (tenantId) {
            console.log(`[TenantMiddleware] Setting context for tenant: ${tenantId}`);
            tenantContext.run(tenantId, () => {
                next();
            });
        } else {
            next();
        }
    }
}
