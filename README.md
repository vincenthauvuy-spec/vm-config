# LOCMNS — Guide de déploiement

## Architecture

```
Internet (port 80)
    │
    ▼
┌─────────────────────────┐
│  Nginx (locmns-nginx)   │
│  ├── /* → Angular       │
│  └── /api/* → Backend   │
└────────────┬────────────┘
             │ réseau interne Docker
    ┌────────┴────────┐
    ▼                 ▼
┌──────────┐    ┌──────────┐
│ Backend  │    │  MariaDB │
│  :8080   │───▶│  :3306   │
└──────────┘    └──────────┘
```

---

## Étape 1 — Préparer la VM

```bash
# Connexion SSH à la VM
ssh user@IP_DE_LA_VM

# Passer root (ou utiliser sudo)
sudo -s
```

---

## Étape 2 — Installer Docker

```bash
chmod +x install-docker.sh
./install-docker.sh

# Se déconnecter/reconnecter pour le groupe docker
exit
ssh user@IP_DE_LA_VM
```

---

## Étape 3 — Structurer les sources

Copie ton projet sur la VM (depuis ton poste) :

```bash
# Depuis ton poste local :
scp -r locmns-deploy/ user@IP_DE_LA_VM:~/
```

Puis place tes sources dans la bonne structure :

```
locmns-deploy/
├── docker-compose.yml
├── .env                    ← à configurer !
├── deploy.sh
├── install-docker.sh
├── db/
│   └── init.sql
├── backend/
│   ├── Dockerfile
│   ├── pom.xml             ← copier depuis ton projet Spring Boot
│   └── src/                ← copier depuis ton projet Spring Boot
└── frontend/
    ├── Dockerfile
    ├── nginx.conf
    ├── package.json        ← copier depuis ton projet Angular
    ├── angular.json        ← copier depuis ton projet Angular
    └── src/                ← copier depuis ton projet Angular
```

```bash
# Exemple de copie des sources Spring Boot
cp -r /chemin/vers/ton/backend/* ~/locmns-deploy/backend/

# Exemple de copie des sources Angular
cp -r /chemin/vers/ton/frontend/* ~/locmns-deploy/frontend/
```

---

## Étape 4 — Configurer les variables d'environnement

```bash
cd ~/locmns-deploy
nano .env
```

Remplis ces valeurs :

```env
DB_ROOT_PASSWORD=un_mot_de_passe_root_solide
DB_NAME=locmns
DB_USER=locmns_user
DB_PASSWORD=un_mot_de_passe_db_solide

# Générer une clé JWT sécurisée :
# openssl rand -hex 64
JWT_SECRET=REMPLACER_PAR_UNE_CLE_LONGUE_ET_ALEATOIRE
JWT_EXPIRATION=86400000
```

---

## Étape 5 — Vérifier le nom du build Angular

Ouvre `frontend/angular.json` et cherche `outputPath` :

```json
"outputPath": "dist/locmns"
```

Si c'est différent de `locmns`, adapte cette ligne dans `frontend/Dockerfile` :

```dockerfile
COPY --from=builder /app/dist/TON_NOM/browser /usr/share/nginx/html
```

> **Note Angular 17+** : le dossier `browser/` est créé automatiquement.  
> Pour Angular 16 et avant, remplace par : `COPY --from=builder /app/dist/TON_NOM /usr/share/nginx/html`

---

## Étape 6 — Vérifier le prefix API backend

Dans `frontend/nginx.conf`, le proxy redirige `/api/` vers le backend.  
Assure-toi que ton `application.properties` (ou `application.yml`) a bien :

```properties
# application.properties
server.servlet.context-path=/api
```

ou que tous tes endpoints commencent par `/api/`.

---

## Étape 7 — Activer l'Actuator Spring Boot (healthcheck)

Dans ton `pom.xml`, vérifie que tu as :

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

Et dans `application.properties` :

```properties
management.endpoints.web.exposure.include=health
management.endpoint.health.show-details=never
```

> Si tu n'utilises pas l'Actuator, retire le healthcheck du `docker-compose.yml`  
> et remplace `condition: service_healthy` par `condition: service_started`.

---

## Étape 8 — Lancer le déploiement

```bash
cd ~/locmns-deploy
chmod +x deploy.sh
./deploy.sh
```

---

## Commandes utiles

```bash
# Voir l'état des conteneurs
docker compose ps

# Logs en temps réel (tous les services)
docker compose logs -f

# Logs d'un service spécifique
docker compose logs -f backend
docker compose logs -f nginx
docker compose logs -f db

# Redémarrer un service
docker compose restart backend

# Arrêter tout
docker compose down

# Arrêter et supprimer les volumes (⚠ supprime la BDD !)
docker compose down -v

# Rebuild après une modification de code
docker compose build backend && docker compose up -d backend
```

---

## Dépannage fréquent

| Symptôme | Commande de diagnostic | Solution |
|---|---|---|
| Page blanche Angular | `docker compose logs nginx` | Vérifier le chemin `dist/` dans le Dockerfile |
| 502 Bad Gateway | `docker compose logs nginx` | Backend pas encore démarré, attendre |
| Erreur BDD | `docker compose logs backend` | Vérifier les variables DB dans `.env` |
| JWT invalide | `docker compose logs backend` | Vérifier `JWT_SECRET` dans `.env` |
| Port 80 occupé | `ss -tlnp \| grep 80` | Arrêter le service qui occupe le port |

---

## Vérification finale

Une fois déployé, teste depuis ton navigateur :

- `http://IP_DE_LA_VM` → Doit afficher l'application Angular
- `http://IP_DE_LA_VM/api/actuator/health` → Doit retourner `{"status":"UP"}`
