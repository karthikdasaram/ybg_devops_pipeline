FROM node:20-alpine

WORKDIR /app

COPY backend/package*.json ./backend/

WORKDIR /app/backend

RUN npm install

WORKDIR /app

COPY . .

WORKDIR /app/backend

EXPOSE 5000

CMD ["npm", "start"]
