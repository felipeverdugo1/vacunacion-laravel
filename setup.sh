#!/bin/bash

echo "🚀 Iniciando el entorno de vacunacion-laravel..."

# 1. Copiar el .env si no existe
if [ ! -f .env ]; then
    echo "📄 Creando archivo .env desde .env.example..."
    cp .env.example .env
fi

# 2. Levantar los contenedores de Docker
docker compose up -d --build

# 3. Permisos de carpetas
echo "🔑 Ajustando permisos de almacenamiento..."
docker compose exec app chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache
docker compose exec app chmod -R 775 /var/www/storage /var/www/bootstrap/cache

# 4. Instalar dependencias PHP
echo "📦 Instalando dependencias de Composer..."
docker compose exec app composer install

# 5. Generar clave de app y migrar la DB
echo "⚙️ Configurando la base de datos..."
docker compose exec app php artisan key:generate
docker compose exec app php artisan migrate:fresh --seed

# 6. Instalar y compilar el Frontend
echo "🎨 Compilando assets de Tailwind..."
docker compose exec app npm install
docker compose exec app npm run dev

echo "✅ ¡Listo! Aplicación disponible en http://localhost:8000"