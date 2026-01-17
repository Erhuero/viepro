# 🚀 Guide de Déploiement - VieProLogiciel

## 📋 Table des matières
1. [Problème Initial](#problème-initial)
2. [Architecture](#architecture)
3. [Solution](#solution)
4. [Déploiement Local (Docker)](#déploiement-local-docker)
5. [Déploiement Production (AWS)](#déploiement-production-aws)
6. [Dépannage](#dépannage)

---

## 🔴 Problème Initial

### Symptômes
- ✅ Connexion fonctionne (`/api/auth/login` → 200 OK)
- ❌ Chargement des données échoue (`/api/stats` → 404 ou 500)
- ❌ Erreur console : "Failed to fetch" ou "Impossible de charger les statistiques"

### Erreur Console
```javascript
GET http://localhost:3000/api/stats 404 (Not Found)
// ou
GET http://window.location.origin/api/stats 404 (Not Found)
```

### Cause Racine
**Confusion entre les URLs côté client et côté serveur dans Next.js :**

```
┌─────────────────────────────────────────────────────────────┐
│                      PROBLÈME                                │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  Navigateur (Client)  →  Frontend (http://localhost:3000)   │
│                              ↓                                │
│                       DEVRAIT ALLER VERS                      │
│                              ↓                                │
│                    Backend (http://localhost:8080)           │
│                                                               │
│  MAIS ALLAIT VERS :                                          │
│                              ↓                                │
│                    Frontend (http://localhost:3000) ❌       │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## 🏗️ Architecture

### Architecture Locale (Docker)

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Machine Locale                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  Navigateur                                                          │
│  (http://localhost:3000)                                             │
│         │                                                            │
│         │ 1. Requêtes directes au backend                           │
│         │    (fetch API_ENDPOINTS.STATS)                            │
│         │    NEXT_PUBLIC_API_URL = http://localhost:8080            │
│         ↓                                                            │
│  ┌─────────────────────┐         ┌──────────────────────┐          │
│  │  Container Frontend │         │  Container Backend   │          │
│  │  (Next.js)          │         │  (Spring Boot)       │          │
│  │  Port: 3000         │         │  Port: 8080          │          │
│  │                     │         │                      │          │
│  │  - Routes API       │────────▶│  - REST API         │          │
│  │    (/api/auth/*)    │  API_URL│    (/api/*)         │          │
│  │                     │    =    │                      │          │
│  │  Utilise:           │backend- │                      │          │
│  │  API_URL pour SSR   │passep...│                      │          │
│  └─────────────────────┘         └──────────────────────┘          │
│                                            │                         │
│                                            ↓                         │
│                                   ┌────────────────┐                │
│                                   │  PostgreSQL    │                │
│                                   │  Port: 5433    │                │
│                                   └────────────────┘                │
└─────────────────────────────────────────────────────────────────────┘
```

### Architecture Production (AWS + Nginx)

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
│  │  Container Frontend   │          │  Container Backend     │       │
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

## ✅ Solution

### Variables d'Environnement Expliquées

| Variable | Contexte | Usage | Valeur Locale | Valeur Production |
|----------|----------|-------|---------------|-------------------|
| `NEXT_PUBLIC_API_URL` | **Client (Navigateur)** | Requêtes directes du navigateur vers le backend | `http://localhost:8080` | `https://passeport-pro.com` |
| `API_URL` | **Serveur Next.js (SSR)** | Routes API Next.js vers backend (container à container) | `http://backend-passeport-vie-pro:8080` | `http://backend-passeport-vie-pro:8080` |

### Modifications Appliquées

#### 1. **Configuration API Centralisée** (`viepro-frontend/src/config/api.ts`)

**Avant (❌ Problématique)** :
```typescript
const getApiBaseUrl = () => {
  if (typeof window !== 'undefined' && process.env.NODE_ENV === 'production') {
    return window.location.origin; // ❌ Retourne http://localhost:3000
  }
  return process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080';
};
```

**Après (✅ Corrigé)** :
```typescript
const getApiBaseUrl = () => {
  // Toujours utiliser NEXT_PUBLIC_API_URL (défini au build time)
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

#### 2. **Routes API Next.js** (`viepro-frontend/src/app/api/auth/*/route.ts`)

**Exemple** (`login/route.ts`) :
```typescript
export async function POST(req: Request) {
  const body = await req.json();
  
  // Utiliser API_URL pour les appels serveur (container à container)
  // ou NEXT_PUBLIC_API_URL en dev local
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
      NEXT_PUBLIC_API_URL: http://localhost:8080  # Pour le navigateur
  environment:
    - NEXT_PUBLIC_API_URL=http://localhost:8080   # Pour le navigateur
    - API_URL=http://backend-passeport-vie-pro:8080  # Pour SSR Next.js
```

**Production** (`docker-compose.production.yml`) :
```yaml
frontend:
  build:
    context: ./viepro-frontend
    args:
      NEXT_PUBLIC_API_URL: https://passeport-pro.com  # Pour le navigateur
  environment:
    - NEXT_PUBLIC_API_URL=https://passeport-pro.com   # Pour le navigateur
    - API_URL=http://backend-passeport-vie-pro:8080   # Pour SSR Next.js
```

#### 4. **Backend - Limite de Taille de Fichier** (`viepro-main/src/main/resources/application.yml`)

```yaml
spring:
  servlet:
    multipart:
      max-file-size: 10MB
      max-request-size: 10MB
```

---

## 🐳 Déploiement Local (Docker)

### Prérequis
- Docker Desktop installé et lancé
- Ports disponibles : 3000 (frontend), 8080 (backend), 5433 (PostgreSQL)

### Fichiers Nécessaires

**1. `.env` (à la racine du projet)** :
```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=postgres
APP_CRYPTO_KEY=votre_clé_32_caractères_minimum
WALLET_PRIVATE_KEY=0xVOTRE_CLÉ_PRIVÉE
CONTRACT_ADDRESS=0xVOTRE_ADRESSE_CONTRAT
INFURA_PROJECT_ID=votre_infura_project_id
INFURA_SECRET_KEY=votre_infura_secret
PINATA_JWT_TOKEN=votre_pinata_jwt
PINATA_URL=https://api.pinata.cloud/pinning
PINATA_GATEWAY_URL=https://gateway.pinata.cloud/ipfs
```

**2. `viepro-frontend/.env.local`** :
```env
NEXT_PUBLIC_API_URL=http://localhost:8080
```

### Commandes de Déploiement

```bash
# 1. Se placer à la racine du projet
cd /chemin/vers/VieProLogiciel

# 2. Arrêter les containers existants (si ils existent)
docker-compose down -v

# 3. Nettoyer les images et le cache (optionnel mais recommandé)
docker system prune -f

# 4. Construire et lancer les containers
docker-compose up --build -d

# 5. Vérifier que tout tourne
docker ps

# 6. Voir les logs en temps réel
docker logs -f frontend
docker logs -f backend-passeport-vie-pro

# 7. Tester
# Ouvrir http://localhost:3000 dans le navigateur
```

### Commandes Utiles

```bash
# Arrêter les containers
docker-compose down

# Arrêter et supprimer les volumes (données effacées)
docker-compose down -v

# Redémarrer un container spécifique
docker-compose restart frontend

# Voir les logs
docker logs frontend --tail 100 --follow
docker logs backend-passeport-vie-pro --tail 100 --follow

# Exécuter une commande dans un container
docker exec -it frontend sh
docker exec -it backend-passeport-vie-pro bash

# Reconstruire sans cache
docker-compose build --no-cache
docker-compose up -d
```

---

## ☁️ Déploiement Production (AWS)

### Prérequis
- Serveur AWS EC2 avec Ubuntu
- Docker et Docker Compose installés sur le serveur
- Nginx configuré
- Certificat SSL (Let's Encrypt) configuré
- Domaine pointant vers l'IP du serveur

### Étape 1 : Préparer les Fichiers en Local

```bash
# 1. Se placer dans le dossier parent du projet
cd /chemin/vers/parent/VieProLogiciel

# 2. Créer une archive ZIP (exclure les gros dossiers)
zip -r viepro-deploy.zip VieProLogiciel \
  -x "*.git*" \
  -x "*node_modules*" \
  -x "*.next*" \
  -x "*target*" \
  -x "*.DS_Store"

# 3. Vérifier la taille du ZIP
ls -lh viepro-deploy.zip
```

### Étape 2 : Transférer sur AWS

```bash
# Remplacez par votre IP AWS et votre clé SSH
scp -i /chemin/vers/votre-cle.pem \
  viepro-deploy.zip \
  ubuntu@XX.XXX.XXX.XX:/home/ubuntu/

# Ou si pas de clé spécifique :
scp viepro-deploy.zip ubuntu@XX.XXX.XXX.XX:/home/ubuntu/
```

### Étape 3 : Déployer sur AWS

```bash
# 1. Connexion SSH au serveur
ssh -i /chemin/vers/votre-cle.pem ubuntu@XX.XXX.XXX.XX

# 2. Nettoyer l'ancien déploiement
cd /home/ubuntu
rm -rf VieProLogiciel
rm -rf __MACOSX

# 3. Décompresser
unzip viepro-deploy.zip
cd VieProLogiciel

# 4. Créer le fichier .env avec les vraies clés de production
nano .env
```

**Contenu du `.env` de production** :
```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=VOTRE_MOT_DE_PASSE_SECURISE_PROD
APP_CRYPTO_KEY=VOTRE_CLE_32_CARACTERES_PRODUCTION
WALLET_PRIVATE_KEY=0xVOTRE_CLE_PRIVEE_PRODUCTION
CONTRACT_ADDRESS=0xVOTRE_ADRESSE_CONTRAT_PRODUCTION
INFURA_PROJECT_ID=votre_infura_project_id_prod
INFURA_SECRET_KEY=votre_infura_secret_prod
PINATA_JWT_TOKEN=votre_pinata_jwt_prod
PINATA_URL=https://api.pinata.cloud/pinning
PINATA_GATEWAY_URL=https://gateway.pinata.cloud/ipfs
```

```bash
# 5. Lancer avec le docker-compose de production
docker compose -f docker-compose.production.yml down -v
docker compose -f docker-compose.production.yml build --no-cache
docker compose -f docker-compose.production.yml up -d

# 6. Vérifier que tout tourne
docker ps

# 7. Voir les logs
docker logs frontend --tail 100
docker logs backend-passeport-vie-pro --tail 100

# 8. Tester l'API en local (sur le serveur)
curl http://localhost:8080/api/stats
# Devrait retourner : {"timestamp":"...","status":403,"error":"Forbidden",...}
# C'est normal ! Le 403 signifie que l'API fonctionne mais demande un token

curl http://localhost:3000
# Devrait retourner du HTML (page Next.js)
```

### Étape 4 : Configuration Nginx

**Fichier** : `/etc/nginx/sites-available/passeport-pro.com`

```nginx
# Redirection HTTP vers HTTPS
server {
    listen 80;
    server_name passeport-pro.com www.passeport-pro.com;
    return 301 https://$host$request_uri;
}

# Configuration HTTPS
server {
    listen 443 ssl;
    server_name passeport-pro.com www.passeport-pro.com;

    # Certificats SSL (Let's Encrypt)
    ssl_certificate /etc/letsencrypt/live/passeport-pro.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/passeport-pro.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    # Taille maximale des fichiers uploadés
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

**Commandes Nginx** :
```bash
# Tester la configuration
sudo nginx -t

# Recharger Nginx
sudo systemctl reload nginx

# Redémarrer Nginx (si nécessaire)
sudo systemctl restart nginx

# Voir les logs Nginx
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

### Étape 5 : Test de Production

```bash
# Depuis votre machine locale

# 1. Tester l'accès HTTPS
curl https://passeport-pro.com

# 2. Tester l'API
curl https://passeport-pro.com/api/stats
# Devrait retourner 403 (normal sans token)

# 3. Ouvrir dans le navigateur
# https://passeport-pro.com
# Se connecter et vérifier que tout fonctionne
```

---

## 🔧 Dépannage

### Problème 1 : "Impossible de charger les statistiques" après connexion

**Symptômes** :
- Connexion réussie
- Dashboard vide
- Console : `GET http://localhost:3000/api/stats 404`

**Solution** :
```bash
# 1. Vérifier que NEXT_PUBLIC_API_URL est correct
# En local :
cat viepro-frontend/.env.local
# Devrait contenir : NEXT_PUBLIC_API_URL=http://localhost:8080

# En production (sur AWS) :
cat viepro-frontend/.env.production
# Devrait contenir : NEXT_PUBLIC_API_URL=https://passeport-pro.com

# 2. Reconstruire le frontend
docker-compose down
docker-compose up --build -d frontend

# 3. Vider le cache du navigateur (Ctrl+Shift+R ou Cmd+Shift+R)
```

### Problème 2 : "500 Internal Server Error" sur `/api/auth/login`

**Symptômes** :
- Erreur à la connexion
- Console : `POST /api/auth/login 500`

**Solution** :
```bash
# 1. Vérifier que le backend est accessible depuis le frontend
docker exec -it frontend sh
wget -O- http://backend-passeport-vie-pro:8080/api/stats
# Devrait retourner du JSON (même si 403)

# 2. Vérifier la variable API_URL dans docker-compose.yml
grep -A 5 "environment:" docker-compose.yml
# Devrait contenir : - API_URL=http://backend-passeport-vie-pro:8080

# 3. Redémarrer les containers
docker-compose restart
```

### Problème 3 : "Maximum upload size exceeded"

**Symptômes** :
- Erreur lors de l'upload d'un fichier
- Message : "Le fichier est trop volumineux"

**Solution** :
```bash
# 1. Vérifier application.yml du backend
cat viepro-main/src/main/resources/application.yml | grep -A 3 "multipart"
# Devrait contenir :
#   multipart:
#     max-file-size: 10MB
#     max-request-size: 10MB

# 2. Si pas présent, ajouter et reconstruire
docker-compose down
docker-compose up --build -d backend-passeport-vie-pro

# 3. En production, vérifier aussi Nginx
sudo nano /etc/nginx/sites-available/passeport-pro.com
# Vérifier : client_max_body_size 50m;
sudo nginx -t && sudo systemctl reload nginx
```

### Problème 4 : Containers qui ne démarrent pas

**Symptômes** :
- `docker ps` ne montre pas tous les containers
- Containers en status "Exited"

**Solution** :
```bash
# 1. Voir les logs d'erreur
docker-compose logs

# 2. Voir les logs d'un container spécifique
docker logs backend-passeport-vie-pro
docker logs frontend

# 3. Vérifier que les ports ne sont pas déjà utilisés
sudo lsof -i :3000
sudo lsof -i :8080
sudo lsof -i :5433

# 4. Tuer les processus qui bloquent (si nécessaire)
sudo kill -9 <PID>

# 5. Nettoyer complètement Docker
docker-compose down -v
docker system prune -a -f
docker-compose up --build -d
```

### Problème 5 : Base de données vide après redémarrage

**Symptômes** :
- Pas d'utilisateurs après redémarrage
- Erreur à la connexion : "Email ou mot de passe incorrect"

**Cause** : Les données PostgreSQL ont été supprimées (volume Docker)

**Solution** :
```bash
# 1. NE JAMAIS utiliser -v en production !
# ❌ docker-compose down -v  # Supprime les volumes (données)
# ✅ docker-compose down      # Garde les volumes

# 2. Recréer un utilisateur admin via l'API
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

### Problème 6 : Auto-remplissage SIRET ne fonctionne pas (Forbidden)

**Symptômes** :
- Message "Forbidden" en rouge sous le champ SIRET
- Les champs entreprise ne se remplissent pas automatiquement
- Console : `403 Forbidden` ou `404` sur `/api/company/siret/...`

**Cause** : L'API gouvernementale `recherche-entreprises.api.gouv.fr` bloque les requêtes provenant de certains serveurs (rate limiting, IP non whitelistée).

**Solution** :

```bash
# 1. Vérifier les logs du container frontend sur AWS
docker logs frontend --tail 100

# Vous devriez voir :
# [API] Tentative avec: https://recherche-entreprises.api.gouv.fr/...
# [API] Échec 403 avec: ...
# [API] Tentative avec: https://api.insee.fr/...

# 2. Si toutes les APIs échouent, c'est normal en production
# Le code a un système de fallback qui permet la saisie manuelle

# 3. (Optionnel) Obtenir une clé API INSEE pour plus de fiabilité
# https://api.insee.fr/catalogue/
# Puis ajouter dans viepro-frontend/.env.production :
# INSEE_API_KEY=votre_cle_api

# 4. Modifier companyData.ts pour utiliser la clé :
# headers: {
#   'Authorization': `Bearer ${process.env.INSEE_API_KEY}`,
#   'Accept': 'application/json',
# }

# 5. Reconstruire le frontend
cd ~/VieProLogiciel
docker compose -f docker-compose.production.yml build frontend
docker compose -f docker-compose.production.yml up -d frontend
```

**Note** : Le système est conçu pour fonctionner même si l'API échoue. L'utilisateur peut toujours remplir manuellement les champs.

### Problème 7 : Certificate SSL expiré

**Symptômes** :
- Navigateur affiche "Connexion non sécurisée"
- Erreur SSL

**Solution** :
```bash
# Sur le serveur AWS

# 1. Renouveler le certificat Let's Encrypt
sudo certbot renew

# 2. Vérifier la date d'expiration
sudo certbot certificates

# 3. Recharger Nginx
sudo systemctl reload nginx

# 4. Pour automatiser le renouvellement (cron)
sudo crontab -e
# Ajouter : 0 0 1 * * certbot renew --quiet && systemctl reload nginx
```

---

## 📊 Checklist de Déploiement

### Local (Docker)
- [ ] Docker Desktop lancé
- [ ] Fichier `.env` créé avec les clés
- [ ] Fichier `viepro-frontend/.env.local` créé
- [ ] `docker-compose up --build -d` réussi
- [ ] `docker ps` montre 3 containers actifs
- [ ] Test connexion sur `http://localhost:3000` OK

### Production (AWS)
- [ ] Fichier `.env.production` créé dans `viepro-frontend/`
- [ ] Archive ZIP créée et transférée sur AWS
- [ ] Fichier `.env` de production créé sur AWS avec vraies clés
- [ ] `docker-compose.production.yml` utilisé
- [ ] Containers démarrés (`docker ps`)
- [ ] Nginx configuré et redémarré
- [ ] Certificat SSL valide
- [ ] Test connexion sur `https://passeport-pro.com` OK
- [ ] Test émission de certificat OK

---

## 📞 Support

Pour toute question ou problème non couvert par ce guide :

1. **Vérifier les logs** :
   ```bash
   docker logs frontend --tail 100
   docker logs backend-passeport-vie-pro --tail 100
   ```

2. **Vérifier la connectivité** :
   ```bash
   # Depuis le container frontend
   docker exec -it frontend sh
   wget -O- http://backend-passeport-vie-pro:8080/api/stats
   ```

3. **Redémarrage complet** :
   ```bash
   docker-compose down
   docker system prune -f
   docker-compose up --build -d
   ```

---

## 🎯 Résumé des Fichiers Clés

| Fichier | Usage | Local | Production |
|---------|-------|-------|------------|
| `docker-compose.yml` | Config Docker locale | ✅ Utilisé | ❌ Ne pas utiliser |
| `docker-compose.production.yml` | Config Docker production | ❌ | ✅ Utilisé |
| `.env` (racine) | Secrets backend | ✅ | ✅ |
| `viepro-frontend/.env.local` | Config dev local | ✅ | ❌ |
| `viepro-frontend/.env.production` | Config prod (build) | ❌ | ✅ |
| `viepro-frontend/src/config/api.ts` | Configuration API | ✅ | ✅ |
| `viepro-main/src/main/resources/application.yml` | Config Spring Boot | ✅ | ✅ |

---

**Date de création** : 13 octobre 2025  
**Version** : 1.0  
**Projet** : VieProLogiciel - Passeport Professionnel sur Blockchain

