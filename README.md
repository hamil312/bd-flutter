# Sistema de Clínica - Flutter + PostgreSQL

Una aplicación Flutter para gestión de pacientes, médicos y citas médicas usando PostgreSQL como base de datos.

## 🚀 Configuración

### 1. Base de Datos PostgreSQL

Asegúrate de tener PostgreSQL instalado y ejecutándose en tu sistema local.

### 2. Configuración de Credenciales

#### Opción A: Configuración de Desarrollo (Recomendado)

1. **Copia el archivo de ejemplo:**
   ```bash
   cp .env.example .env
   ```

2. **Edita el archivo `.env` con tus credenciales:**
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=clinica
   DB_USER=postgres
   DB_PASSWORD=tu_password_real
   ```

3. **Configura las credenciales en el código:**
   Edita `lib/repository/dev_db_config.dart` y actualiza la contraseña:
   ```dart
   static const DbConfig local = DbConfig(
     host: 'localhost',
     port: 5432,
     database: 'clinica',
     username: 'postgres',
     password: 'tu_password_real', // ⚠️ CAMBIA ESTA CONTRASEÑA
   );
   ```

#### Opción B: Configuración Manual

La aplicación incluye una pantalla de configuración que te permite ingresar las credenciales manualmente cada vez que inicias la app.

### 3. Estructura de la Base de Datos

Ejecuta los siguientes comandos SQL para crear las tablas necesarias:

```sql
-- Crear base de datos
CREATE DATABASE clinica;

-- Usar la base de datos
\c clinica;

-- Crear tabla de pacientes
CREATE TABLE public.pacientes (
    id SERIAL PRIMARY KEY,
    dni VARCHAR(20) NOT NULL UNIQUE,
    nombres VARCHAR(255) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    sexo CHAR(1) NOT NULL CHECK (sexo IN ('M', 'F')),
    telefono VARCHAR(20),
    email VARCHAR(255),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Crear tabla de médicos
CREATE TABLE public.medicos (
    id SERIAL PRIMARY KEY,
    nombres VARCHAR(255) NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    email VARCHAR(255)
);

-- Crear tabla de citas
CREATE TABLE public.citas (
    id SERIAL PRIMARY KEY,
    paciente_id INTEGER NOT NULL REFERENCES pacientes(id),
    medico_id INTEGER NOT NULL REFERENCES medicos(id),
    fecha_cita DATE NOT NULL,
    hora_cita TIME NOT NULL,
    motivo TEXT NOT NULL,
    estado VARCHAR(50) DEFAULT 'programada'
);
```

## 🏃‍♂️ Ejecutar la Aplicación

1. **Instala las dependencias:**
   ```bash
   flutter pub get
   ```

2. **Ejecuta la aplicación:**
   ```bash
   flutter run
   ```

## 📁 Estructura del Proyecto

```
lib/
├── controller/           # Controladores de negocio
│   ├── cita_controller.dart
│   ├── medico_controller.dart
│   └── paciente_controller.dart
├── model/               # Modelos de datos
│   ├── cita.dart
│   ├── medico.dart
│   └── paciente.dart
├── repository/          # Capa de acceso a datos
│   ├── cita_repository.dart
│   ├── db_connection.dart
│   ├── dev_db_config.dart    # ⚠️ NO SUBIR AL REPOSITORIO
│   ├── medico_repository.dart
│   └── paciente_repository.dart
├── pacientes_list_screen.dart    # Pantalla principal
├── paciente_registro_screen.dart # Pantalla de registro
└── main.dart
```

## 🔒 Seguridad

- **Nunca subas credenciales reales al repositorio**
- El archivo `dev_db_config.dart` está en `.gitignore`
- El archivo `.env` está en `.gitignore`
- Usa variables de entorno en producción

## 📱 Funcionalidades

- ✅ Lista de pacientes con búsqueda por DNI
- ✅ Registro de nuevos pacientes
- ✅ Conexión automática a BD local (desarrollo)
- ✅ Configuración manual de conexión a BD
- ✅ Validaciones de formularios
- ✅ Manejo de errores y estados de carga

## 🛠️ Tecnologías

- **Flutter**: Framework de UI
- **PostgreSQL**: Base de datos
- **postgres package**: Driver de PostgreSQL para Dart

## 📝 Notas de Desarrollo

- La aplicación intenta conectar automáticamente con la configuración de desarrollo
- Si falla, muestra la pantalla de configuración manual
- Todas las operaciones de BD son asíncronas con manejo de errores
- La búsqueda de pacientes usa `LIKE` para coincidencias parciales
