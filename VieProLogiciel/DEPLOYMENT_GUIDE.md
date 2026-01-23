# Deployment Guide - VieProLogiciel

## Table of Contents
1. [Initial Problem](#initial-problem)
2. [Architecture](#architecture)
3. [Solution](#solution)
4. [Local Deployment (Docker)](#local-deployment-docker)
5. [Production Deployment (AWS)](#production-deployment-aws)
6. [Troubleshooting](#troubleshooting)

---

## Initial Problem

### Symptoms
- Connection works (`/api/auth/login` → 200 OK)
- Data loading fails (`/api/stats` → 404 or 500)
- Console error: "Failed to fetch" or "Unable to load statistics"

### Console Error
```javascript
GET http://localhost:3000/api/stats 404 (Not Found)
// or
GET http://window.location.origin/api/stats 404 (Not Found)
```

### Root Cause
**Confusion between client-side and server-side URLs in Next.js:**

```
┌─────────────────────────────────────────────────────────────┐
│                      PROBLEM                                │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  Browser (Client)  →  Frontend (http://localhost:3000)   │
│                              ↓                                │
│                       SHOULD GO TO                          │
│                              ↓                                │
│                    Backend (http://localhost:8080)           │
│                                                               │
│  BUT WENT TO:                                                │
│                              ↓                                │
│                    Frontend (http://localhost:3000) ❌       │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## Architecture

### Local Architecture (Docker)

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Local Machine                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  Browser                                                          │
│  (http://localhost:3000)                                             │
│         │                                                            │
│         │ 1. Direct requests to backend                           │
│         │    (fetch API_ENDPOINTS.STATS)                            │
│         │    NEXT_PUBLIC_API_URL = http://localhost:8080            │
│         ↓                                                            │
│  ┌─────────────────────┐         ┌──────────────────────┐          │
│  │  Frontend Container │         │  Backend Container   │          │
│  │  (Next.js)          │         │  (Spring Boot)       │          │
│  │  Port: 3000         │         │  Port: 8080          │          │
│  │                     │         │                      │          │
│  │  - API Routes       │────────▶│  - REST API         │          │
│  │    (/api/auth/*)    │  API_URL│    (/api/*)         │          │
│  │                     │    =    │                      │          │
│  │  Uses:              │backend- │                      │          │
│  │  API_URL for SSR    │passep...│                      │          │
│  └─────────────────────┘         └──────────────────────┘          │
│                                            │                         │
│                                            ↓                         │
│                                   ┌────────────────┐                │
│                                   │  PostgreSQL    │                │
│                                   │  Port: 5433    │                │
│                                   └────────────────┘                │
└─────────────────────────────────────────────────────────────────────┘
```

### Production Architecture (AWS + Nginx)

```
┌──────────────────────────────────────────────────────────────────────┐
│                       Internet (HTTPS)                                │
└────────────────────────────────┬─────────────────────────────────────┘
                                 │
                                 ↓
                 https://passeport-pro.com
                                 │
┌────────────────────────────────┼─────────────────────────────────────┐
│                         AWS EC2 Instance                              │
├────────────────────────────────┼─────────────────────────────────────┤
│                                │                                       │
│                         ┌──────▼──────┐                               │
│                         │    Nginx    │                               │
│                         │   (Port 443)│                               │
│                         └──────┬──────┘                               │
│                                │                                       │
│              ┌─────────────────┴─────────────────┐                   │
│              │                                    │                    │
│         location /                          location /api/            │
│              │                                    │                    │
│              ↓                                    ↓                    │
│  ┌───────────────────────┐          ┌────────────────────────┐       │
│  │  Frontend Container   │          │  Backend Container     │       │
│  │  (Next.js Production) │          │  (Spring Boot)         │       │
│  │  127.0.0.1:3000       │          │  127.0.0.1:8080        │       │
│  │                       │          │                        │       │
│  │  NEXT_PUBLIC_API_URL  │          │  REST API              │       │
│  │  = https://           │          │  - /api/auth/*         │       │
│  │    passeport-pro.com  │          │  - /api/users          │       │
│  │                       │          │  - /api/stats          │       │
│  │  API_URL              │─────────▶│  - /api/documents      │       │
│  │  = http://backend-... │ (Docker) │                        │       │
│  └───────────────────────┘  network └────────────────────────┘       │
│                                               │                        │
│                                               ↓                        │
│                                      ┌─────────────────┐              │
│                                      │  PostgreSQL     │              │
│                                      │  127.0.0.1:5433 │              │
│                                      └─────────────────┘              │
└──────────────────────────────────────────────────────────────────────┘
```

---

## Solution

### Environment Variables Explained

| Variable | Context | Usage | Local Value | Production Value |
|----------|----------|-------|---------------|-------------------|
| `NEXT_PUBLIC_API_URL` | **Client (Browser)** | Direct browser requests to backend | `http://localhost:8080` | `https://passeport-pro.com` |
| `API_URL` | **Next.js Server (SSR)** | Next.js API routes to backend (container to container) | `http://backend-passeport-vie-pro:8080` | `http://backend-passeport-vie-pro:8080` |

### Applied Modifications

#### 1. **Centralized API Configuration** (`viepro-frontend/src/config/api.ts`)

**Before (Problematic)** :
```typescript
const getApiBaseUrl = () => {
  if (typeof window !== 'undefined' && process.env.NODE_ENV === 'production') {
    return window.location.origin; // Returns http://localhost:3000
  }
  return process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080';
};
```

**After (Fixed)** :
```typescript
const getApiBaseUrl = () => {
  // Always use NEXT_PUBLIC_API_URL (defined at build time)
  return process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080';
};

export const API_BASE_URL = getApiBaseUrl();

export const API_ENDPOINTS = {
  AUTH: {
    LOGIN: `${API_BASE_URL}/api/auth/login`,
    ME: `${API_BASE_URL}/api/auth/me`,
    // ...
  },
  USERS: `${API_BASE_URL}/api/users`,
  STATS: `${API_BASE_URL}/api/stats`,
  DOCUMENTS: `${API_BASE_URL}/api/documents`,
};
```

#### 2. **Next.js API Routes** (`viepro-frontend/src/app/api/auth/*/route.ts`)

**Example** (`login/route.ts`) :
```typescript
export async function POST(req: Request) {
  const body = await req.json();
  
  // Use API_URL for server calls (container to container)
  // or NEXT_PUBLIC_API_URL in local dev
  const baseUrl = (
    process.env.API_URL || 
    process.env.NEXT_PUBLIC_API_URL || 
    'http://localhost:8080'
  ).replace(/\s+$/g, '').replace(/\/$/, '');
  
  const res = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  
  const data = await res.json();
  return NextResponse.json(data, { status: res.status });
}
```

#### 3. **Docker Compose**

**Local** (`docker-compose.yml`) :
```yaml
frontend:
  build:
    context: ./viepro-frontend
    args:
      NEXT_PUBLIC_API_URL: http://localhost:8080  # For browser
  environment:
    - NEXT_PUBLIC_API_URL=http://localhost:8080   # For browser
    - API_URL=http://backend-passeport-vie-pro:8080  # For SSR Next.js
```

**Production** (`docker-compose.production.yml`) :
```yaml
frontend:
  build:
    context: ./viepro-frontend
    args:
      NEXT_PUBLIC_API_URL: https://passeport-pro.com  # For browser
  environment:
    - NEXT_PUBLIC_API_URL=https://passeport-pro.com   # For browser
    - API_URL=http://backend-passeport-vie-pro:8080   # For SSR Next.js
```

#### 4. **Backend - File Size Limit** (`viepro-main/src/main/resources/application.yml`)

```yaml
spring:
  servlet:
    multipart:
      max-file-size: 10MB
      max-request-size: 10MB
```

---

## Local Deployment (Docker)

### Prerequisites
- Docker Desktop installed and running
- Available ports: 3000 (frontend), 8080 (backend), 5433 (PostgreSQL)

### Required Files

**1. `.env` (at project root)** :
```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=postgres
APP_CRYPTO_KEY=your_32_character_minimum_key
WALLET_PRIVATE_KEY=0xYOUR_PRIVATE_KEY
CONTRACT_ADDRESS=0xYOUR_CONTRACT_ADDRESS
INFURA_PROJECT_ID=your_infura_project_id
INFURA_SECRET_KEY=your_infura_secret
PINATA_JWT_TOKEN=your_pinata_jwt
PINATA_URL=https://api.pinata.cloud/pinning
PINATA_GATEWAY_URL=https://gateway.pinata.cloud/ipfs
```

**2. `viepro-frontend/.env.local`** :
```env
NEXT_PUBLIC_API_URL=http://localhost:8080
```

### Deployment Commands

```bash
# 1. Navigate to project root
cd /path/to/VieProLogiciel

# 2. Stop existing containers (if they exist)
docker-compose down -v

# 3. Clean images and cache (optional but recommended)
docker system prune -f

# 4. Build and start containers
docker-compose up --build -d

# 5. Verify everything is running
docker ps

# 6. View real-time logs
docker logs -f frontend
docker logs -f backend-passeport-vie-pro

# 7. Test
# Open http://localhost:3000 in browser
```

### Useful Commands

```bash
# Stop containers
docker-compose down

# Stop and remove volumes (data erased)
docker-compose down -v

# Restart a specific container
docker-compose restart frontend

# View logs
docker logs frontend --tail 100 --follow
docker logs backend-passeport-vie-pro --tail 100 --follow

# Execute a command in a container
docker exec -it frontend sh
docker exec -it backend-passeport-vie-pro bash

# Rebuild without cache
docker-compose build --no-cache
docker-compose up -d
```

---

## Production Deployment (AWS)

### Prerequisites
- AWS EC2 server with Ubuntu
- Docker and Docker Compose installed on server
- Nginx configured
- SSL certificate (Let's Encrypt) configured
- Domain pointing to server IP

### Step 1: Prepare Files Locally

```bash
# 1. Navigate to parent folder of project
cd /path/to/parent/VieProLogiciel

# 2. Create ZIP archive (exclude large folders)
zip -r viepro-deploy.zip VieProLogiciel \
  -x "*.git*" \
  -x "*node_modules*" \
  -x "*.next*" \
  -x "*target*" \
  -x "*.DS_Store"

# 3. Check ZIP size
ls -lh viepro-deploy.zip
```

### Step 2: Transfer to AWS

```bash
# Replace with your AWS IP and SSH key
scp -i /path/to/your-key.pem \
  viepro-deploy.zip \
  ubuntu@XX.XXX.XXX.XX:/home/ubuntu/

# Or if no specific key:
scp viepro-deploy.zip ubuntu@XX.XXX.XXX.XX:/home/ubuntu/
```

### Step 3: Deploy on AWS

```bash
# 1. SSH connection to server
ssh -i /path/to/your-key.pem ubuntu@XX.XXX.XXX.XX

# 2. Clean old deployment
cd /home/ubuntu
rm -rf VieProLogiciel
rm -rf __MACOSX

# 3. Extract
unzip viepro-deploy.zip
cd VieProLogiciel

# 4. Create .env file with real production keys
nano .env
```

**Production `.env` content** :
```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=YOUR_SECURE_PROD_PASSWORD
APP_CRYPTO_KEY=YOUR_32_CHAR_PRODUCTION_KEY
WALLET_PRIVATE_KEY=0xYOUR_PRIVATE_KEY_PRODUCTION
CONTRACT_ADDRESS=0xYOUR_CONTRACT_ADDRESS_PRODUCTION
INFURA_PROJECT_ID=your_infura_project_id_prod
INFURA_SECRET_KEY=your_infura_secret_prod
PINATA_JWT_TOKEN=your_pinata_jwt_prod
PINATA_URL=https://api.pinata.cloud/pinning
PINATA_GATEWAY_URL=https://gateway.pinata.cloud/ipfs
```

```bash
# 5. Launch with production docker-compose
docker compose -f docker-compose.production.yml down -v
docker compose -f docker-compose.production.yml build --no-cache
docker compose -f docker-compose.production.yml up -d

# 6. Verify everything is running
docker ps

# 7. View logs
docker logs frontend --tail 100
docker logs backend-passeport-vie-pro --tail 100

# 8. Test API locally (on server)
curl http://localhost:8080/api/stats
# Should return: {"timestamp":"...","status":403,"error":"Forbidden",...}
# This is normal! 403 means API works but requires token

curl http://localhost:3000
# Should return HTML (Next.js page)
```

### Step 4: Nginx Configuration

**File** : `/etc/nginx/sites-available/passeport-pro.com`

```nginx
# HTTP to HTTPS redirect
server {
    listen 80;
    server_name passeport-pro.com www.passeport-pro.com;
    return 301 https://$host$request_uri;
}

# HTTPS configuration
server {
    listen 443 ssl;
    server_name passeport-pro.com www.passeport-pro.com;

    # SSL certificates (Let's Encrypt)
    ssl_certificate /etc/letsencrypt/live/passeport-pro.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/passeport-pro.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    # Maximum upload file size
    client_max_body_size 50m;

    # Frontend (Next.js)
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_cache_bypass $http_upgrade;
    }

    # Backend (Spring Boot)
    location /api/ {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

**Nginx Commands** :
```bash
# Test configuration
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx

# Restart Nginx (if necessary)
sudo systemctl restart nginx

# View Nginx logs
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

### Step 5: Production Testing

```bash
# From your local machine

# 1. Test HTTPS access
curl https://passeport-pro.com

# 2. Test API
curl https://passeport-pro.com/api/stats
# Should return 403 (normal without token)

# 3. Open in browser
# https://passeport-pro.com
# Log in and verify everything works
```

---

## Troubleshooting

### Problem 1: "Unable to load statistics" after login

**Symptoms** :
- Login successful
- Empty dashboard
- Console: `GET http://localhost:3000/api/stats 404`

**Solution** :
```bash
# 1. Verify NEXT_PUBLIC_API_URL is correct
# Locally:
cat viepro-frontend/.env.local
# Should contain: NEXT_PUBLIC_API_URL=http://localhost:8080

# In production (on AWS):
cat viepro-frontend/.env.production
# Should contain: NEXT_PUBLIC_API_URL=https://passeport-pro.com

# 2. Rebuild frontend
docker-compose down
docker-compose up --build -d frontend

# 3. Clear browser cache (Ctrl+Shift+R or Cmd+Shift+R)
```

### Problem 2: "500 Internal Server Error" on `/api/auth/login`

**Symptoms** :
- Error on login
- Console: `POST /api/auth/login 500`

**Solution** :
```bash
# 1. Verify backend is accessible from frontend
docker exec -it frontend sh
wget -O- http://backend-passeport-vie-pro:8080/api/stats
# Should return JSON (even if 403)

# 2. Verify API_URL variable in docker-compose.yml
grep -A 5 "environment:" docker-compose.yml
# Should contain: - API_URL=http://backend-passeport-vie-pro:8080

# 3. Restart containers
docker-compose restart
```

### Problem 3: "Maximum upload size exceeded"

**Symptoms** :
- Error when uploading file
- Message: "File is too large"

**Solution** :
```bash
# 1. Check backend application.yml
cat viepro-main/src/main/resources/application.yml | grep -A 3 "multipart"
# Should contain:
#   multipart:
#     max-file-size: 10MB
#     max-request-size: 10MB

# 2. If not present, add and rebuild
docker-compose down
docker-compose up --build -d backend-passeport-vie-pro

# 3. In production, also check Nginx
sudo nano /etc/nginx/sites-available/passeport-pro.com
# Verify: client_max_body_size 50m;
sudo nginx -t && sudo systemctl reload nginx
```

### Problem 4: Containers won't start

**Symptoms** :
- `docker ps` doesn't show all containers
- Containers in "Exited" status

**Solution** :
```bash
# 1. View error logs
docker-compose logs

# 2. View logs of specific container
docker logs backend-passeport-vie-pro
docker logs frontend

# 3. Verify ports are not already in use
sudo lsof -i :3000
sudo lsof -i :8080
sudo lsof -i :5433

# 4. Kill blocking processes (if necessary)
sudo kill -9 <PID>

# 5. Completely clean Docker
docker-compose down -v
docker system prune -a -f
docker-compose up --build -d
```

### Problem 5: Empty database after restart

**Symptoms** :
- No users after restart
- Login error: "Invalid email or password"

**Cause**: PostgreSQL data was deleted (Docker volume)

**Solution** :
```bash
# 1. NEVER use -v in production!
# docker-compose down -v  # Deletes volumes (data)
# docker-compose down      # Keeps volumes

# 2. Recreate admin user via API
curl -X POST https://passeport-pro.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@viepro.com",
    "password": "password",
    "prenom": "Admin",
    "nom": "VieProAdmin",
    "role": "SUPER_ADMIN",
    "telephone": "0600000000"
  }'
```

### Problem 6: SIRET auto-fill not working (Forbidden)

**Symptoms** :
- "Forbidden" message in red under SIRET field
- Company fields don't auto-fill
- Console: `403 Forbidden` or `404` on `/api/company/siret/...`

**Cause**: Government API `recherche-entreprises.api.gouv.fr` blocks requests from certain servers (rate limiting, IP not whitelisted).

**Solution** :

```bash
# 1. Check frontend container logs on AWS
docker logs frontend --tail 100

# You should see:
# [API] Attempt with: https://recherche-entreprises.api.gouv.fr/...
# [API] Failed 403 with: ...
# [API] Attempt with: https://api.insee.fr/...

# 2. If all APIs fail, this is normal in production
# Code has a fallback system that allows manual entry

# 3. (Optional) Get INSEE API key for more reliability
# https://api.insee.fr/catalogue/
# Then add to viepro-frontend/.env.production:
# INSEE_API_KEY=your_api_key

# 4. Modify companyData.ts to use key:
# headers: {
#   'Authorization': `Bearer ${process.env.INSEE_API_KEY}`,
#   'Accept': 'application/json',
# }

# 5. Rebuild frontend
cd ~/VieProLogiciel
docker compose -f docker-compose.production.yml build frontend
docker compose -f docker-compose.production.yml up -d frontend
```

**Note**: System is designed to work even if API fails. User can always fill fields manually.

### Problem 7: SSL certificate expired

**Symptoms** :
- Browser displays "Unsecured connection"
- SSL error

**Solution** :
```bash
# On AWS server

# 1. Renew Let's Encrypt certificate
sudo certbot renew

# 2. Check expiration date
sudo certbot certificates

# 3. Reload Nginx
sudo systemctl reload nginx

# 4. To automate renewal (cron)
sudo crontab -e
# Add: 0 0 1 * * certbot renew --quiet && systemctl reload nginx
```

---

## Deployment Checklist

### Local (Docker)
- [ ] Docker Desktop running
- [ ] `.env` file created with keys
- [ ] `viepro-frontend/.env.local` file created
- [ ] `docker-compose up --build -d` successful
- [ ] `docker ps` shows 3 active containers
- [ ] Test connection on `http://localhost:3000` OK

### Production (AWS)
- [ ] `.env.production` file created in `viepro-frontend/`
- [ ] ZIP archive created and transferred to AWS
- [ ] Production `.env` file created on AWS with real keys
- [ ] `docker-compose.production.yml` used
- [ ] Containers started (`docker ps`)
- [ ] Nginx configured and restarted
- [ ] SSL certificate valid
- [ ] Test connection on `https://passeport-pro.com` OK
- [ ] Test certificate issuance OK

---

## Support

For any questions or issues not covered by this guide:

1. **Check logs** :
   ```bash
   docker logs frontend --tail 100
   docker logs backend-passeport-vie-pro --tail 100
   ```

2. **Check connectivity** :
   ```bash
   # From frontend container
   docker exec -it frontend sh
   wget -O- http://backend-passeport-vie-pro:8080/api/stats
   ```

3. **Complete restart** :
   ```bash
   docker-compose down
   docker system prune -f
   docker-compose up --build -d
   ```

---

## Key Files Summary

| File | Usage | Local | Production |
|------|-------|-------|------------|
| `docker-compose.yml` | Local Docker config | Used | Do not use |
| `docker-compose.production.yml` | Production Docker config | | Used |
| `.env` (root) | Backend secrets | Used | Used |
| `viepro-frontend/.env.local` | Local dev config | Used | |
| `viepro-frontend/.env.production` | Production config (build) | | Used |
| `viepro-frontend/src/config/api.ts` | API configuration | Used | Used |
| `viepro-main/src/main/resources/application.yml` | Spring Boot config | Used | Used |

---

**Creation Date**: October 13, 2025  
**Version**: 1.0  
**Project**: VieProLogiciel - Professional Passport on Blockchain
