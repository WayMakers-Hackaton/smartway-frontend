# Build do APK do SmartWay (Flutter Android) dentro de um container.
# O container só GERA o APK; o app roda no celular/emulador.
#
# Uso (na raiz do repo do Flutter):
#   docker build \
#     --build-arg API_URL=http://192.168.0.10:8080/api \
#     --output type=local,dest=./saida .
#   -> APK em ./saida/app-release.apk

# Troque pela versão do `flutter --version` da sua máquina
ARG FLUTTER_VERSION=3.27.1

FROM ghcr.io/cirruslabs/flutter:${FLUTTER_VERSION} AS build
ARG API_URL=http://10.0.2.2:8080/api
WORKDIR /app

# Dependências primeiro (aproveita cache do Docker)
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Código e build
COPY . .
RUN flutter test
RUN flutter build apk --release --dart-define=API_URL=${API_URL}

# Estágio final só com o APK, para exportar com --output
FROM scratch AS export
COPY --from=build /app/build/app/outputs/flutter-apk/app-release.apk /app-release.apk
