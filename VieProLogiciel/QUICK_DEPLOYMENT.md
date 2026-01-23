# Quick Production Deployment

## Automatic Deployment (Recommended)

### Prerequisites
- SSH access configured to AWS: `ssh ubuntu@your-aws-ip`
- `.env` file configured on the AWS server

### Single Command

```bash
# From your local machine
cd /Users/constantin/Desktop/VieProLogiciel
chmod +x deploy-production.sh
./deploy-production.sh your-aws-ip
```

The script will:
1. Check configuration files
2. Create a ZIP archive
3. Transfer to AWS via SCP
4. Extract on the server
5. Verify the `.env` file
6. Rebuild and restart Docker containers

---

## Manual Deployment

### 1. Prepare the Archive

```bash
# From the parent folder
cd /Users/constantin/Desktop
zip -r viepro-deploy.zip VieProLogiciel \
  -x "*.git*" \
  -x "*node_modules*" \
  -x "*.next*" \
  -x "*target*" \
  -x "*.DS_Store"
```

### 2. Transfer to AWS

```bash
scp viepro-deploy.zip ubuntu@YOUR_IP:/home/ubuntu/
```

### 3. Deploy on AWS

```bash
# Connect via SSH
ssh ubuntu@YOUR_IP

# Clean old deployment
cd /home/ubuntu
rm -rf VieProLogiciel __MACOSX

# Extract
unzip viepro-deploy.zip
cd VieProLogiciel

# Check .env file
nano .env  # Edit if necessary

# Restart with Docker
docker compose -f docker-compose.production.yml down
docker compose -f docker-compose.production.yml build --no-cache
docker compose -f docker-compose.production.yml up -d

# Check containers
docker ps

# View logs
docker logs frontend --tail 50
docker logs backend-passeport-vie-pro --tail 50
```

---

## After Deployment

### Verifications

```bash
# 1. Test backend API
curl http://localhost:8080/api/stats
# Should return 403 (normal without token)

# 2. Test frontend
curl http://localhost:3000
# Should return HTML

# 3. Test HTTPS
curl https://passeport-pro.com
```

### Real-time Logs

```bash
# Frontend
docker logs -f frontend

# Backend
docker logs -f backend-passeport-vie-pro

# PostgreSQL
docker logs -f bd-passeport-vie-pro
```

### Restart a Service

```bash
# Restart only frontend
docker compose -f docker-compose.production.yml restart frontend

# Restart only backend
docker compose -f docker-compose.production.yml restart backend-passeport-vie-pro

# Restart everything
docker compose -f docker-compose.production.yml restart
```

---

## Quick Troubleshooting

### Problem: Containers won't start

```bash
docker ps -a  # See all containers (even stopped)
docker logs <container_name>  # View errors
```

### Problem: Port already in use

```bash
sudo lsof -i :3000
sudo lsof -i :8080
sudo kill -9 <PID>
```

### Problem: Empty database

```bash
# Create an admin user
curl -X POST http://localhost:8080/api/auth/register \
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

### Problem: SIRET auto-fill not working

**This is normal in production!** Government APIs may block requests.

**Solution**: Fill fields manually or get an INSEE API key:
- https://api.insee.fr/catalogue/

```bash
# Add to .env.production (frontend)
INSEE_API_KEY=your_api_key
```

### Problem: Nginx not working

```bash
# Check config
sudo nginx -t

# Reload
sudo systemctl reload nginx

# Restart
sudo systemctl restart nginx

# View logs
sudo tail -f /var/log/nginx/error.log
```

---

## Rollback

If the new deployment doesn't work:

```bash
cd /home/ubuntu

# List backups
ls -lah | grep backup

# Restore old deployment
mv VieProLogiciel VieProLogiciel.failed
mv VieProLogiciel.backup.YYYYMMDD_HHMMSS VieProLogiciel

# Restart
cd VieProLogiciel
docker compose -f docker-compose.production.yml up -d
```

---

## Important Files

| File | Location | Usage |
|------|----------|-------|
| `docker-compose.production.yml` | Project root | Docker config for production |
| `.env` | Project root (AWS) | Backend secrets |
| `.env.production` | `viepro-frontend/` | Frontend production config |
| `deploy-production.sh` | Project root | Automatic deployment script |
| `DEPLOYMENT_GUIDE.md` | Project root | Complete guide (architecture, troubleshooting) |

---

## Important Environment Variables

### `.env` (Backend - project root on AWS)

```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=CHANGE_ME
APP_CRYPTO_KEY=CHANGE_ME_32_CHARS_MIN
WALLET_PRIVATE_KEY=0xCHANGE_ME
CONTRACT_ADDRESS=0xCHANGE_ME
INFURA_PROJECT_ID=CHANGE_ME
INFURA_SECRET_KEY=CHANGE_ME
PINATA_JWT_TOKEN=CHANGE_ME
PINATA_URL=https://api.pinata.cloud/pinning
PINATA_GATEWAY_URL=https://gateway.pinata.cloud/ipfs
```

### `.env.production` (Frontend - viepro-frontend/)

```env
NEXT_PUBLIC_API_URL=https://passeport-pro.com
NODE_ENV=production
```

---

## Deployment Checklist

- [ ] `.env` file configured on AWS
- [ ] `.env.production` file in `viepro-frontend/`
- [ ] Archive created and transferred
- [ ] Containers rebuilt without errors
- [ ] `docker ps` shows 3 active containers
- [ ] Test connection `https://passeport-pro.com` OK
- [ ] Test admin login OK
- [ ] Test certificate issuance OK

---

**See `DEPLOYMENT_GUIDE.md` for more details (architecture, advanced troubleshooting)**
