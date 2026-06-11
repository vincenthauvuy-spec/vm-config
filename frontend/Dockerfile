# ─────────────────────────────────────────────────
# Étape 1 : Build Angular
# ─────────────────────────────────────────────────
FROM node:22-alpine AS builder

WORKDIR /app

# Copie des fichiers de dépendances en premier (cache npm)
COPY package*.json ./
RUN npm ci --silent

# Copie des sources et build production
COPY . .
RUN npm run build -- --configuration production

# ─────────────────────────────────────────────────
# Étape 2 : Nginx servant les fichiers statiques
# ─────────────────────────────────────────────────
FROM nginx:1.27-alpine

# Supprime la config par défaut
RUN rm /etc/nginx/conf.d/default.conf

# Copie la config custom
COPY nginx.conf /etc/nginx/conf.d/locmns.conf

# Copie les fichiers buildés depuis l'étape 1
# ⚠️  Adapter "locmns" si ton outputPath dans angular.json est différent
COPY --from=builder /app/dist/locmns/browser /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
