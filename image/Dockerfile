# Image de base : Node.js 22, version légère (alpine)
FROM node:22-alpine

# Dossier de travail dans l'image
WORKDIR /app

# On copie d'abord le manifeste, puis on installe les dépendances de production
COPY package.json ./
RUN npm install --omit=dev

# Ensuite seulement, on copie l'application
COPY app.js ./

# On n'exécute pas l'app en administrateur
USER node

# Le livre d'or écoute sur le port 3000
EXPOSE 3000

# Commande de démarrage
CMD ["node", "app.js"]
