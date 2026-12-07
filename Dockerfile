# Stage 1: Build Flutter Web
FROM ghcr.io/cirruslabs/flutter:latest AS build

WORKDIR /app
COPY . .

RUN git -C /sdks/flutter fetch --depth 1 origin tag 3.50.2 && git -C /sdks/flutter checkout FETCH_HEAD
RUN flutter pub get
RUN [ -f .env ] || echo "# env" > .env
RUN flutter build web --release

# Stage 2: Serve with Nginx on port 5177
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 5177

CMD ["nginx", "-g", "daemon off;"]
