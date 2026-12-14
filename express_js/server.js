import 'dotenv/config';
import app from './src/app.js';

const PORT = Number.parseInt(process.env.PORT, 10) || 3000;

const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`SIP-UKM Express API berjalan pada http://localhost:${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/api/health`);
});

process.on('SIGINT', () => {
  console.log('\nMenutup server...');
  server.close(() => process.exit(0));
});
