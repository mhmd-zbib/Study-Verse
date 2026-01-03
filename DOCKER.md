# StudyVerse Docker Setup

## Quick Start

1. **Copy environment file:**
```bash
cp .env.example .env
```

2. **Edit `.env` with your credentials** (optional - defaults are provided)

3. **Start containers:**
```bash
docker-compose up -d
```

4. **Run database setup:**
```bash
docker-compose exec php-server php setup.php
```

5. **Access the API:**
- API: http://localhost:8080
- MySQL: localhost:3306

## Commands

**Start services:**
```bash
docker-compose up -d
```

**Stop services:**
```bash
docker-compose down
```

**View logs:**
```bash
docker-compose logs -f php-server
docker-compose logs -f mysql
```

**Rebuild containers:**
```bash
docker-compose up -d --build
```

**Access PHP container:**
```bash
docker-compose exec php-server bash
```

**Access MySQL:**
```bash
docker-compose exec mysql mysql -u studyverse_user -p studyverse
```

**Reset database (WARNING: deletes all data):**
```bash
docker-compose down -v
docker-compose up -d
docker-compose exec php-server php setup.php
```

## Environment Variables

Edit `.env` to customize:
- `DB_NAME` - Database name (default: studyverse)
- `DB_USER` - Database user (default: studyverse_user)
- `DB_PASS` - Database password (default: studyverse_pass)
- `DB_PORT` - MySQL port (default: 3306)
- `DB_ROOT_PASSWORD` - MySQL root password

## Troubleshooting

**Connection refused:**
Wait for MySQL to be ready:
```bash
docker-compose logs mysql
```

**Permission errors:**
```bash
docker-compose down
sudo chown -R $USER:$USER .
docker-compose up -d
```

**Port already in use:**
Change ports in `.env` or `docker-compose.yml`
