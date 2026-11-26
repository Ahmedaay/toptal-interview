import { Request, Response, Router } from 'express';
import prisma from '../../../prisma/prisma-client';

const router = Router();

router.get('/health', async (req: Request, res: Response) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    res.json({ status: 'ok', version: process.env.APP_VERSION || 'dev' });
  } catch (error) {
    res.status(503).json({ status: 'unavailable' });
  }
});

export default router;
