# Stage 1: Build the Flutter Web app
FROM ghcr.io/cirruslabs/flutter:3.24.0 AS build

WORKDIR /app
COPY . .

# Ensure dependencies are fetched and build the web app
RUN flutter pub get
RUN flutter build web --release

# Stage 2: Serve the app using Nginx
FROM nginx:alpine

# Copy the build output to Nginx's default public folder
COPY --from=build /app/build/web /usr/share/nginx/html

# Copy the custom Nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 8080 (default for Cloud Run)
EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
