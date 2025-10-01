# 1. start-docker.bat - Docker'ı başlatma scripti
# D:\danubex-dashboard\start-docker.bat
@echo off
echo ========================================
echo DanubeX Docker Services Starting...
echo ========================================
echo.

REM Docker Desktop kontrolü
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Docker Desktop bulunamadi!
    echo Lutfen Docker Desktop'i baslatin.
    pause
    exit /b 1
)

REM Docker klasörünü oluştur
if not exist docker (
    mkdir docker
    echo [INFO] Docker klasoru olusturuldu.
)

REM init.sql dosyasını kontrol et
if not exist docker\init.sql (
    echo [WARNING] docker\init.sql bulunamadi!
    echo Lutfen init.sql dosyasini olusturun.
)

REM Eski container'ları temizle
echo [INFO] Eski container'lar temizleniyor...
docker-compose down 2>nul

REM Container'ları başlat
echo [INFO] Docker container'lar baslatiliyor...
docker-compose up -d

REM Biraz bekle
timeout /t 5 /nobreak >nul

REM Container durumunu kontrol et
echo.
echo [INFO] Container durumu:
docker-compose ps

REM PostgreSQL bağlantısını test et
echo.
echo [INFO] PostgreSQL baglantisi test ediliyor...
timeout /t 3 /nobreak >nul
docker exec danubex-postgres pg_isready -U postgres

if %errorlevel% equ 0 (
    echo [SUCCESS] PostgreSQL hazir!
) else (
    echo [WARNING] PostgreSQL henuz hazir degil, biraz bekleyin...
)

echo.
echo ========================================
echo Servisler:
echo ========================================
echo PostgreSQL:    localhost:5432
echo PgAdmin:       http://localhost:5050
echo Redis:         localhost:6379
echo.
echo PgAdmin Login:
echo Email:         admin@danubex.com  
echo Password:      admin123
echo.
echo Database:
echo Host:          localhost
echo Port:          5432
echo Database:      danubex_trading
echo Username:      postgres
echo Password:      danubex2024
echo ========================================
echo.
pause

---
# 2. stop-docker.bat - Docker'ı durdurma scripti
# D:\danubex-dashboard\stop-docker.bat
@echo off
echo Stopping Docker containers...
docker-compose down
echo All containers stopped!
pause

---
# 3. reset-docker.bat - Docker'ı sıfırlama scripti
# D:\danubex-dashboard\reset-docker.bat
@echo off
echo ========================================
echo WARNING: This will delete all data!
echo ========================================
echo.
set /p confirm="Are you sure? (yes/no): "
if /i "%confirm%" neq "yes" (
    echo Operation cancelled.
    pause
    exit /b 0
)

echo.
echo Removing containers and volumes...
docker-compose down -v
docker volume rm danubex-dashboard_postgres_data 2>nul
docker volume rm danubex-dashboard_redis_data 2>nul
echo.
echo All data cleared!
echo Run start-docker.bat to start fresh.
pause

---
# 4. backend/config/database.js - Backend database connection
# D:\danubex-dashboard\backend\config\database.js
const { Sequelize } = require('sequelize');
require('dotenv').config();

// PostgreSQL Docker connection
const sequelize = new Sequelize(
  process.env.DB_NAME || 'danubex_trading',
  process.env.DB_USER || 'postgres', 
  process.env.DB_PASSWORD || 'danubex2024',
  {
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    dialect: 'postgres',
    logging: false, // SQL sorgularını konsola yazdırma
    pool: {
      max: 5,
      min: 0,
      acquire: 30000,
      idle: 10000
    }
  }
);

// Test connection function
const testConnection = async () => {
  try {
    await sequelize.authenticate();
    console.log('✅ PostgreSQL (Docker) bağlantısı başarılı!');
    console.log(`📍 Host: ${process.env.DB_HOST || 'localhost'}:${process.env.DB_PORT || 5432}`);
    console.log(`📁 Database: ${process.env.DB_NAME || 'danubex_trading'}`);
    return true;
  } catch (error) {
    console.error('❌ PostgreSQL bağlantı hatası:', error.message);
    console.log('🔧 Docker container\'ın çalıştığından emin olun: docker-compose ps');
    return false;
  }
};

module.exports = { sequelize, testConnection };

---
# 5. backend/test-db.js - Database bağlantı test scripti
# D:\danubex-dashboard\backend\test-db.js
const { sequelize, testConnection } = require('./config/database');

async function testDatabaseConnection() {
  console.log('==========================================');
  console.log('DanubeX Database Connection Test');
  console.log('==========================================\n');
  
  // Test connection
  const connected = await testConnection();
  
  if (connected) {
    try {
      // Test query
      const result = await sequelize.query('SELECT NOW() as current_time', { 
        type: sequelize.QueryTypes.SELECT 
      });
      console.log('✅ Test query başarılı!');
      console.log(`⏰ Server time: ${result[0].current_time}`);
      
      // Check if tables exist
      const tables = await sequelize.query(
        "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'",
        { type: sequelize.QueryTypes.SELECT }
      );
      
      console.log('\n📊 Mevcut tablolar:');
      if (tables.length > 0) {
        tables.forEach(t => console.log(`  - ${t.table_name}`));
      } else {
        console.log('  ❌ Henüz tablo yok. init.sql çalıştırılmamış olabilir.');
      }
      
    } catch (error) {
      console.error('❌ Query hatası:', error.message);
    }
  } else {
    console.log('\n🔧 Çözüm önerileri:');
    console.log('1. Docker Desktop\'ın açık olduğundan emin olun');
    console.log('2. start-docker.bat dosyasını çalıştırın');
    console.log('3. docker-compose ps ile container durumunu kontrol edin');
  }
  
  console.log('\n==========================================');
  process.exit(0);
}

testDatabaseConnection();

---
# 6. backend/package.json güncelleme
# D:\danubex-dashboard\backend\package.json
{
  "name": "danubex-backend",
  "version": "1.0.0",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js",
    "test-db": "node test-db.js",
    "docker:up": "cd .. && start-docker.bat",
    "docker:down": "cd .. && stop-docker.bat"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "dotenv": "^16.0.3",
    "sequelize": "^6.32.1",
    "pg": "^8.11.1",
    "pg-hstore": "^2.3.4",
    "bcryptjs": "^2.4.3",
    "jsonwebtoken": "^9.0.0",
    "redis": "^4.6.7",
    "axios": "^1.4.0",
    "ws": "^8.13.0"
  },
  "devDependencies": {
    "nodemon": "^3.0.1"
  }
}