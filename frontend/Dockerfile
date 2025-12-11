# Build Stage
FROM ghcr.io/cirruslabs/flutter:3.24.5 AS build

WORKDIR /app

COPY pubspec.* ./
RUN flutter pub get

COPY . .

# Accept build argument for API URL
ARG API_URL=http://localhost:3000
RUN flutter build web --release --no-tree-shake-icons --dart-define=API_URL=$API_URL

# Serve Stage
FROM nginx:alpine

# Copy built assets
COPY --from=build /app/build/web /usr/share/nginx/html

# Copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
