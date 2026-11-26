import { NextFunction, Request, Response } from 'express';

type Level = 'info' | 'warn' | 'error';

export const log = (level: Level, message: string, fields: Record<string, unknown> = {}) => {
  const line = JSON.stringify({ time: new Date().toISOString(), level, message, ...fields });
  if (level === 'error') {
    console.error(line);
  } else {
    console.log(line);
  }
};

export const requestLogger = (req: Request, res: Response, next: NextFunction) => {
  if (req.path === '/api/health') {
    return next();
  }
  const start = process.hrtime.bigint();
  res.on('finish', () => {
    const durationMs = Number(process.hrtime.bigint() - start) / 1e6;
    log(res.statusCode >= 500 ? 'error' : 'info', 'request', {
      method: req.method,
      path: req.originalUrl.split('?')[0],
      status: res.statusCode,
      duration_ms: Math.round(durationMs * 100) / 100,
      user_agent: req.get('user-agent'),
      ip: req.get('x-forwarded-for')?.split(',')[0].trim() || req.ip,
    });
  });
  next();
};
