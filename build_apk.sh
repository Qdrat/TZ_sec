#!/bin/bash

# Скрипт для сборки APK файла Flutter приложения

set -e

echo "📱 Сборка APK файла для сервиса ремонта..."

# Проверка наличия Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter не установлен. Устанавливаем..."
    
    # Скачивание и установка Flutter
    cd /tmp
    wget -O flutter_linux.tar.xz https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
    tar xf flutter_linux.tar.xz
    sudo mv flutter /opt/
    echo 'export PATH="$PATH:/opt/flutter/bin"' >> ~/.bashrc
    export PATH="$PATH:/opt/flutter/bin"
    
    # Установка зависимостей
    sudo apt-get update
    sudo apt-get install -y curl file git unzip xz-utils zip libglu1-mesa
    sudo apt-get install -y openjdk-11-jdk
    
    # Настройка Android SDK
    sudo mkdir -p /opt/android-sdk
    cd /opt/android-sdk
    wget -O commandlinetools.zip https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip
    unzip commandlinetools.zip
    mkdir -p cmdline-tools/latest
    mv cmdline-tools/* cmdline-tools/latest/ 2>/dev/null || true
    rm commandlinetools.zip
    
    echo 'export ANDROID_HOME="/opt/android-sdk"' >> ~/.bashrc
    echo 'export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"' >> ~/.bashrc
    export ANDROID_HOME="/opt/android-sdk"
    export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
    
    # Принятие лицензий
    yes | sdkmanager --licenses
    
    # Установка необходимых компонентов
    sdkmanager "platform-tools" "platforms;android-33" "build-tools;33.0.0"
    
    echo "✅ Flutter и Android SDK установлены."
    echo "⚠️ Перезайдите в систему для применения изменений PATH."
fi

# Переход в директорию frontend
cd "$(dirname "$0")/frontend"

echo "📦 Получение зависимостей Flutter..."
flutter pub get

echo "🔧 Настройка подписи APK..."
# Создание keystore для подписи APK
if [ ! -f android/app/upload-keystore.jks ]; then
    keytool -genkey -v -keystore android/app/upload-keystore.jks \
        -keyalg RSA -keysize 2048 -validity 10000 \
        -alias upload \
        -storepass android \
        -keypass android \
        -dname "CN=RepairService, OU=Dev, O=RepairService, L=Moscow, S=Moscow, C=RU"
fi

# Создание key.properties
cat > android/key.properties << EOF
storePassword=android
keyPassword=android
keyAlias=upload
storeFile=upload-keystore.jks
EOF

echo "🏗️ Сборка release APK..."
flutter build apk --release

# Проверка успешности сборки
if [ -f build/app/outputs/flutter-apk/app-release.apk ]; then
    echo "✅ APK файл успешно создан!"
    echo "📁 Расположение: $(pwd)/build/app/outputs/flutter-apk/app-release.apk"
    
    # Копирование APK в корневую директорию проекта
    cp build/app/outputs/flutter-apk/app-release.apk ../repair_service_app.apk
    
    echo "📱 APK скопирован в корневую директорию проекта: repair_service_app.apk"
    echo ""
    echo "📊 Информация о сборке:"
    ls -lh ../repair_service_app.apk
    
else
    echo "❌ Ошибка при сборке APK. Проверьте логи выше."
    exit 1
fi

echo ""
echo "🎉 Сборка завершена успешно!"
echo "📱 APK файл готов для установки и тестирования."
