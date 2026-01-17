# ⚡ Déploiement Rapide en Production

## 🚀 Déploiement Automatique (Recommandé)

### Prérequis
- Accès SSH configuré vers AWS : `ssh ubuntu@votre-ip-aws`
- Fichier `.env` configuré sur le serveur AWS

### Commande Unique

```bash
# Depuis votre machine locale
cd /Users/constantin/Desktop/VieProLogiciel
chmod +x deploy-production.sh
./deploy-production.sh votre-ip-aws
```

Le script va :
1. ✅ Vérifier les fichiers de configuration
2. 📦 Créer une archive ZIP
3. 📤 Transférer sur AWS via SCP
4. 📂 Décompresser sur le serveur
5. 🔐 Vérifier le fichier `.env`
6. 🐳 Reconstruire et redémarrer les containers Docker

---

## 🔧 Déploiement Manuel

### 1. Préparer l'Archive

```bash
# Depuis le dossier parent
cd /Users/constantin/Desktop
zip -r viepro-deploy.zip VieProLogiciel \
  -x "*.git*" \
  -x "*node_modules*" \
  -x "*.next*" \
  -x "*target*" \
  -x "*.DS_Store"
```

### 2. Transférer sur AWS

```bash
scp viepro-deploy.zip ubuntu@VOTRE_IP:/home/ubuntu/
```

### 3. Déployer sur AWS

```bash
# Se connecter en SSH
ssh ubuntu@VOTRE_IP

# Nettoyer l'ancien déploiement
cd /home/ubuntu
rm -rf VieProLogiciel __MACOSX

# Décompresser
unzip viepro-deploy.zip
cd VieProLogiciel

# Vérifier le fichier .env
nano .env  # Éditer si nécessaire

# Redémarrer avec Docker
docker compose -f docker-compose.production.yml down
docker compose -f docker-compose.production.yml build --no-cache
docker compose -f docker-compose.production.yml up -d

# Vérifier les containers
docker ps

# Voir les logs
docker logs frontend --tail 50
docker logs backend-passeport-vie-pro --tail 50
```

---

## 📝 Après le Déploiement

### Vérifications

```bash
# 1. Tester l'API backend
curl http://localhost:8080/api/stats
# Devrait retourner 403 (normal sans token)

# 2. Tester le frontend
curl http://localhost:3000
# Devrait retourner du HTML

# 3. Tester HTTPS
curl https://passeport-pro.com
```

### Logs en Temps Réel

```bash
# Frontend
docker logs -f frontend

# Backend
docker logs -f backend-passeport-vie-pro

# PostgreSQL
docker logs -f bd-passeport-vie-pro
```

### Redémarrer un Service

```bash
# Redémarrer seulement le frontend
docker compose -f docker-compose.production.yml restart frontend

# Redémarrer seulement le backend
docker compose -f docker-compose.production.yml restart backend-passeport-vie-pro

# Redémarrer tout
docker compose -f docker-compose.production.yml restart
```

---

## 🐛 Dépannage Express

### Problème : Containers ne démarrent pas

```bash
docker ps -a  # Voir tous les containers (même arrêtés)
docker logs <nom_container>  # Voir les erreurs
```

### Problème : Port déjà utilisé

```bash
sudo lsof -i :3000
sudo lsof -i :8080
sudo kill -9 <PID>
```

### Problème : Base de données vide

```bash
# Créer un utilisateur admin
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

### Problème : Auto-remplissage SIRET ne fonctionne pas

**C'est normal en production !** Les APIs gouvernementales peuvent bloquer les requêtes.

**Solution** : Remplir manuellement les champs ou obtenir une clé API INSEE :
- https://api.insee.fr/catalogue/

```bash
# Ajouter dans .env.production (frontend)
INSEE_API_KEY=votre_cle_api
```

### Problème : Nginx ne fonctionne pas

```bash
# Vérifier la config
sudo nginx -t

# Recharger
sudo systemctl reload nginx

# Redémarrer
sudo systemctl restart nginx

# Voir les logs
sudo tail -f /var/log/nginx/error.log
```

---

## 🔄 Rollback (Retour en Arrière)

Si le nouveau déploiement ne fonctionne pas :

```bash
cd /home/ubuntu

# Lister les backups
ls -lah | grep backup

# Restaurer l'ancien déploiement
mv VieProLogiciel VieProLogiciel.failed
mv VieProLogiciel.backup.YYYYMMDD_HHMMSS VieProLogiciel

# Redémarrer
cd VieProLogiciel
docker compose -f docker-compose.production.yml up -d
```

---

## 📊 Fichiers Importants

| Fichier | Emplacement | Usage |
|---------|-------------|-------|
| `docker-compose.production.yml` | Racine du projet | Config Docker pour production |
| `.env` | Racine du projet (AWS) | Secrets backend |
| `.env.production` | `viepro-frontend/` | Config frontend production |
| `deploy-production.sh` | Racine du projet | Script de déploiement automatique |
| `DEPLOYMENT_GUIDE.md` | Racine du projet | Guide complet (architecture, dépannage) |

---

## ⚙️ Variables d'Environnement Importantes

### `.env` (Backend - racine du projet sur AWS)

```env
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=CHANGER_MOI
APP_CRYPTO_KEY=CHANGER_MOI_32_CARACTERES_MIN
WALLET_PRIVATE_KEY=0xCHANGER_MOI
CONTRACT_ADDRESS=0xCHANGER_MOI
INFURA_PROJECT_ID=CHANGER_MOI
INFURA_SECRET_KEY=CHANGER_MOI
PINATA_JWT_TOKEN=CHANGER_MOI
PINATA_URL=https://api.pinata.cloud/pinning
PINATA_GATEWAY_URL=https://gateway.pinata.cloud/ipfs
```

### `.env.production` (Frontend - viepro-frontend/)

```env
NEXT_PUBLIC_API_URL=https://passeport-pro.com
NODE_ENV=production
```

---

## 🎯 Checklist de Déploiement

- [ ] Fichier `.env` configuré sur AWS
- [ ] Fichier `.env.production` dans `viepro-frontend/`
- [ ] Archive créée et transférée
- [ ] Containers reconstruits sans erreur
- [ ] `docker ps` montre 3 containers actifs
- [ ] Test connexion `https://passeport-pro.com` OK
- [ ] Test connexion admin OK
- [ ] Test émission de certificat OK

---

**Voir `DEPLOYMENT_GUIDE.md` pour plus de détails (architecture, dépannage avancé)**

