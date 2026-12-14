import path from 'node:path';
import { fileURLToPath } from 'node:url';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';

import { testDatabase } from './config/database.js';
import authRoutes from './routes/authRoutes.js';
import ukmRoutes from './routes/ukmRoutes.js';
import activityRoutes from './routes/activityRoutes.js';
import membershipRoutes from './routes/membershipRoutes.js';
import registrationRoutes from './routes/registrationRoutes.js';
import ticketRoutes from './routes/ticketRoutes.js';
import profileRoutes from './routes/profileRoutes.js';

const app = express();

app.use(helmet());
app.use(cors({
  origin: process.env.CORS_ORIGIN === '*' ? '*' : (process.env.CORS_ORIGIN || '*').split(','),
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));

const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 300,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { success: false, message: 'Terlalu banyak request. Coba lagi nanti.' }
});
app.use('/api', apiLimiter);

app.get('/', (req, res) => {
  res.json({ success: true, message: 'SIP-UKM Express API aktif.' });
});

const folderIni = path.dirname(fileURLToPath(import.meta.url));
const berkasOpenApi = path.resolve(folderIni, '..', '..', 'openapi_sip_ukm.yaml');

app.get('/openapi.yaml', (req, res) => {
  res.type('application/yaml').sendFile(berkasOpenApi);
});

app.get('/docs', (req, res) => {
  res.type('html').send(`<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8" />
  <title>Dokumentasi API SIP-UKM</title>
  <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css" />
</head>
<body>
  <div id="swagger"></div>
  <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
  <script>
    SwaggerUIBundle({ url: '/openapi.yaml', dom_id: '#swagger' });
  </script>
</body>
</html>`);
});

app.get('/api/health', async (req, res, next) => {
  try {
    const database = await testDatabase();
    res.json({ success: true, message: 'API dan database terhubung.', database });
  } catch (error) {
    next(error);
  }
});

app.use('/api/auth', authRoutes);
app.use('/api/ukm', ukmRoutes);
app.use('/api/kegiatan', activityRoutes);
app.use('/api/pendaftaran-anggota', membershipRoutes);
app.use('/api/registrasi-kegiatan', registrationRoutes);
app.use('/api/tiket', ticketRoutes);
app.use('/api/profil', profileRoutes);

app.use((req, res) => {
  res.status(404).json({ success: false, message: `Endpoint ${req.method} ${req.originalUrl} tidak ditemukan.` });
});

app.use((error, req, res, next) => {
  console.error(error);
  if (error.code === 'ER_NO_SUCH_TABLE' || error.code === 'ER_BAD_FIELD_ERROR') {
    return res.status(500).json({
      success: false,
      message: 'Struktur database tidak sesuai dengan API. Periksa migration Laravel.',
      detail: process.env.NODE_ENV === 'development' ? error.message : undefined
    });
  }
  res.status(500).json({
    success: false,
    message: 'Terjadi kesalahan pada server.',
    detail: process.env.NODE_ENV === 'development' ? error.message : undefined
  });
});

export default app;
