#!/bin/bash
# ========== SCRIPT DE INICIALIZACIÓN POSTGRESQL ==========
# Ejecutar ANTES de levantar n8n con docker-compose
# 
# Uso:
#   psql -h localhost -U postgres -f init-data.sh
# 
# chmod +x init-data.sh
#
# O directamente:
#   ./init-data.sh
#

set -e


# Cargar variables desde .env si existe
if [ -f .env ]; then
  export $(grep -v '^#' .env | xargs)
fi

# Variables desde entorno o valores por defecto
POSTGRES_USER="${POSTGRES_USER:-postgres}"
POSTGRES_DB="${POSTGRES_DB:-n8n}"
N8N_USER="${N8N_USER:-n8n_user}"
N8N_PASSWORD="${N8N_PASSWORD:-CAMBIAR_ESTO}"

echo "=========================================="
echo "Inicializando PostgreSQL para n8n"
echo "=========================================="

# Conectarse como postgres (el script se ejecuta con permisos)
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" << EOSQL

  -- ========== CREAR BASE DE DATOS ==========
  CREATE DATABASE $POSTGRES_DB;
  
  -- ========== CREAR USUARIO NO-ROOT ==========
  -- Esto es importante por seguridad: no usar usuario root para n8n
  CREATE USER $N8N_USER WITH PASSWORD '$N8N_PASSWORD';
  
  -- ========== OTORGAR PERMISOS ==========
  -- Conectarse a la BD n8n
  \c $POSTGRES_DB
  
  -- Otorgar todos los privilegios en la BD
  GRANT ALL PRIVILEGES ON DATABASE $POSTGRES_DB TO $N8N_USER;
  
  -- Otorgar permisos en esquema público (para crear tablas)
  GRANT ALL ON SCHEMA public TO $N8N_USER;
  
  -- Permitir crear índices y secuencias
  GRANT CREATE ON SCHEMA public TO $N8N_USER;
  
  -- ========== VERIFICACIÓN ==========
  -- Verificar que el usuario fue creado
  SELECT 'Usuario creado exitosamente: ' || usename 
  FROM pg_user WHERE usename = '$N8N_USER';

EOSQL

echo "=========================================="
echo "✓ Base de datos inicializada correctamente"
echo "=========================================="
echo ""
echo "Credenciales creadas:"
echo "  Usuario: $N8N_USER"
echo "  Base de datos: $POSTGRES_DB"
echo ""
echo "Próximo paso:"
echo "  1. Copiar las credenciales al archivo .env"
echo "  2. Ejecutar: docker-compose up -d"
echo ""
