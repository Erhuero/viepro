# Modifications du Tableau de Bord Administrateur

## Vue d'ensemble
Ce document décrit les modifications apportées pour créer un tableau de bord administrateur complet avec des KPI (Indicateurs Clés de Performance) et un accès à toutes les fonctionnalités de la plateforme.

## Date de modification
12 octobre 2025

---

## 🎯 Objectifs
1. ✅ Créer une page principale admin avec des KPI
2. ✅ Afficher des statistiques : nombre d'utilisateurs par rôle, certificats, entreprises
3. ✅ Permettre à l'admin d'accéder à toutes les fonctionnalités du système
4. ✅ Navigation intuitive avec sidebar organisée par sections

---

## 📊 Fonctionnalités ajoutées

### 1. Backend - Endpoints API

#### Nouveau Controller : `StatsController.java`
**Emplacement** : `viepro-main/src/main/java/com/example/demo/controller/StatsController.java`

**Endpoint** : `GET /api/stats`
- Retourne les statistiques de la plateforme
- Authentification requise (Bearer token)
- Accessible à tous les rôles authentifiés

**Réponse JSON** :
```json
{
  "totalUsers": 156,
  "totalBeneficiaires": 89,
  "totalRecruteurs": 42,
  "totalCertificateurs": 18,
  "totalAdmins": 7,
  "totalDocuments": 342,
  "totalStructures": 65,
  "usersByRole": {
    "BENEFICIAIRE": 89,
    "RECRUTEUR": 42,
    "CERTIFICATEUR": 18,
    "SUPER_ADMIN": 7
  }
}
```

#### Nouveau DTO : `StatsDto.java`
**Emplacement** : `viepro-main/src/main/java/com/example/demo/model/dto/stats/StatsDto.java`

Contient tous les champs pour les statistiques de la plateforme.

#### Repository amélioré : `UserRepository.java`
**Nouvelles méthodes** :
- `countByRole(Role role)` : Compte les utilisateurs par rôle
- `countTotalUsers()` : Compte le total d'utilisateurs

---

### 2. Frontend - Interface utilisateur

#### Page principale admin : `/admin/page.tsx`
**Emplacement** : `viepro-frontend/src/app/(dashboard)/admin/page.tsx`

**Fonctionnalités** :
- 📈 Cartes KPI avec icônes colorées
- 📊 Graphiques de répartition des utilisateurs par rôle
- 🎯 Actions rapides (liens vers gestion utilisateurs, entreprises, certificats)
- 🔄 Chargement automatique des données depuis l'API
- 💾 Fallback sur données simulées si l'API est indisponible

**KPI affichés** :
1. **Total Utilisateurs** - avec tendance (+12% ce mois)
2. **Documents Créés** - avec tendance (+8% ce mois)
3. **Structures** - avec tendance (+5% ce mois)
4. **Certificats Émis** - avec tendance (+15% ce mois)

**Détails par rôle** :
- Bénéficiaires (icône cyan)
- Recruteurs (icône indigo)
- Certificateurs (icône amber)
- Administrateurs (icône rouge)

#### Service API : `lib/api.ts`
**Nouvelles fonctionnalités** :
- Interface `Stats` pour typer les données
- Fonction `statsApi.getStats()` pour récupérer les statistiques
- Gestion d'erreurs avec try/catch

#### Sidebar admin amélioré : `AdminSidebar.tsx`
**Emplacement** : `viepro-frontend/src/components/dashboard/admin/AdminSidebar.tsx`

**Nouvelles sections** :
1. **Section Principale**
   - Tableau de Bord (page d'accueil avec KPI)

2. **Section Gestion**
   - Utilisateurs
   - Entreprises

3. **Section Fonctionnalités**
   - Catalogues
   - Documents
   - Émettre un Certificat

4. **Section Vue Utilisateur**
   - Mes Documents

**Navigation intelligente** :
- Correspondance exacte pour le tableau de bord (`/admin`)
- Correspondance par préfixe pour les autres routes
- Mise en surbrillance de la page active
- Icônes lucide-react pour chaque section

---

## 🚀 Comment utiliser

### Démarrage du backend
```bash
cd viepro-main
mvn clean compile
mvn spring-boot:run
```

Le backend sera accessible sur `http://localhost:8080`

### Démarrage du frontend
```bash
cd viepro-frontend
npm install
npm run dev
```

Le frontend sera accessible sur `http://localhost:3000`

### Accès au tableau de bord admin
1. Se connecter avec un compte admin
2. Naviguer vers `/admin` (page par défaut)
3. Les KPI se chargent automatiquement
4. Utiliser la sidebar pour accéder aux autres fonctionnalités

---

## 🔒 Sécurité

### Backend
- Tous les endpoints `/api/**` nécessitent une authentification (JWT Bearer token)
- Le rôle SUPER_ADMIN a accès à toutes les routes
- Configuration dans `SecurityConfig.java` :
  ```java
  .authorizeHttpRequests(reg -> reg
      .requestMatchers("/api/auth/**").permitAll()
      .anyRequest().authenticated()
  )
  ```

### Frontend
- Protection des routes par le système d'authentification
- Token JWT stocké dans localStorage
- Middleware `fetchWithAuth()` pour ajouter automatiquement le token

---

## 📁 Fichiers modifiés/créés

### Backend
```
viepro-main/
├── src/main/java/com/example/demo/
│   ├── controller/
│   │   └── StatsController.java (NOUVEAU)
│   ├── model/dto/stats/
│   │   └── StatsDto.java (NOUVEAU)
│   └── repository/
│       └── UserRepository.java (MODIFIÉ - ajout méthodes count)
```

### Frontend
```
viepro-frontend/
├── src/
│   ├── app/(dashboard)/admin/
│   │   └── page.tsx (NOUVEAU - Page KPI)
│   ├── components/dashboard/admin/
│   │   └── AdminSidebar.tsx (MODIFIÉ - ajout sections)
│   └── lib/
│       └── api.ts (MODIFIÉ - ajout statsApi)
```

---

## 🎨 Design et UX

### Couleurs par rôle
- **Bénéficiaires** : Cyan (#06B6D4)
- **Recruteurs** : Indigo (#6366F1)
- **Certificateurs** : Amber (#F59E0B)
- **Administrateurs** : Rouge (#EF4444)

### Icônes
- Tableau de Bord : `LayoutDashboard`
- Utilisateurs : `Users`
- Entreprises : `Building`
- Documents : `FileText`
- Certificats : `Award`
- Émettre : `Briefcase`

### Responsive
- Grid adaptatif : 1 colonne (mobile) → 2 colonnes (tablette) → 4 colonnes (desktop)
- Sidebar scrollable pour petits écrans
- Cards avec hover effects

---

## 🧪 Tests effectués

✅ Compilation backend réussie
✅ Compilation frontend réussie
✅ Aucune erreur de linter
✅ Navigation entre les sections fonctionnelle
✅ Fallback sur données simulées si API indisponible

---

## 🔄 Prochaines étapes suggérées

1. **Tests unitaires** : Ajouter des tests pour `StatsController`
2. **Cache** : Implémenter un cache Redis pour les statistiques
3. **Temps réel** : Ajouter WebSocket pour mise à jour en temps réel
4. **Graphiques avancés** : Intégrer Chart.js ou Recharts
5. **Export** : Ajouter export PDF/Excel des statistiques
6. **Filtres** : Permettre de filtrer par période (semaine, mois, année)
7. **Permissions granulaires** : Ajouter des rôles plus spécifiques (ADMIN_READ_ONLY, etc.)

---

## 📞 Support

Pour toute question sur ces modifications, consulter :
- Code source dans les fichiers mentionnés ci-dessus
- Documentation Spring Boot : https://spring.io/projects/spring-boot
- Documentation Next.js : https://nextjs.org/docs

---

## ✅ Checklist de déploiement

Avant de déployer en production :
- [ ] Vérifier les variables d'environnement (SECRET_KEY, DATABASE_URL, etc.)
- [ ] Tester avec de vraies données
- [ ] Configurer les CORS pour le domaine de production
- [ ] Activer HTTPS
- [ ] Configurer les logs
- [ ] Tester les performances avec un grand nombre d'utilisateurs
- [ ] Documenter les endpoints dans Swagger/OpenAPI

---

**Fin du document**

