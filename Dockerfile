# Build do APK do SmartWay (Flutter Android) dentro de um container.
# O container só GERA o APK; o app roda no celular/emulador.
#
# Uso (na raiz do repo do Flutter):
#   docker build --output type=local,dest=./saida .          -> API de develop
#   docker build \
#     --build-arg API_BASE_URL=http://192.168.0.10:8080/api \
#     --output type=local,dest=./saida .                     -> back local
#   -> APK em ./saida/app-release.apk

# Troque pela versão do `flutter --version` da sua máquina
ARG FLUTTER_VERSION=3.47.6

FROM ghcr.io/cirruslabs/flutter:${FLUTTER_VERSION} AS build
ARG API_BASE_URL=https://smartway-develop.devopsenac.com/api
WORKDIR /app

# Dependências primeiro (aproveita cache do Docker)
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Código e build
COPY . .
RUN flutter test
RUN flutter build apk --release --dart-define=API_BASE_URL=${API_BASE_URL}

# Estágio final só com o APK, para exportar com --output
FROM scratch AS export
COPY --from=build /app/build/app/outputs/flutter-apk/app-release.apk /app-release.apk
