# FastFood App 🍔🥤

Una aplicación de delivery de comida completa, construida con **Flutter** para el frontend y **Supabase** como backend autogestionado. Este proyecto demuestra una arquitectura moderna, segura y escalable, ideal para perfiles de desarrollador Full-stack o Mobile Senior.

## 🚀 Características Principales

- **Multi-rol:** Flujos diferenciados para **Clientes**, **Restaurantes** y **SuperAdmins**.
- **Gestión de Carrito:** Persistencia de estado y cálculo automático de totales.
- **Pedidos en Tiempo Real:** Seguimiento del estado del pedido (Pendiente, Preparando, Enviado, Entregado).
- **Seguridad de Nivel Industrial (RLS):** Base de datos blindada con *Row Level Security* (RLS). Los usuarios solo pueden ver y editar sus propios datos.
- **Backend Agnostico (RPC):** Lógica de negocio crítica (como la creación de pedidos) migrada a funciones de base de datos en PostgreSQL para garantizar atomicidad y seguridad.
- **Gestión de Direcciones:** Sistema de selección y geolocalización de entregas por usuario.

## 🛠️ Stack Tecnológico

- **Frontend:** Flutter SDK
- **Estado:** Riverpod (StateNotifier & Providers)
- **Navegación:** GoRouter
- **Backend:** Supabase (PostgreSQL, Auth, Storage)
- **Lógica de Servidor:** PostgreSQL Functions (RPC) & Triggers.
- **Diseño:** Custom UI con animaciones suaves y una estética premium.

## ⚙️ Instalación y Configuración Local

### 1. Requisitos Previos

- Flutter (última versión estable)
- Docker (para correr Supabase localmente)
- Node.js & npm (para la CLI de Supabase)

### 2. Clonar y Dependencias

```bash
git clone <url-del-repo>
cd fastfood_app
flutter pub get
```

### 3. Levantar el Backend (Supabase Local)

Este proyecto utiliza Docker para correr una instancia local de Supabase.

```bash
# Iniciar servicios de Supabase
npx supabase start
```
*Esto levantará la base de datos, aplicará automáticamente todas las migraciones en `supabase/migrations/` y te dará las claves necesarias.*

### 4. Configuración del Frontend

Abre el archivo `lib/core/constants/app_constants.dart` y actualiza la URL y la Anon Key con los valores proporcionados por el comando anterior:

```dart
static const supabaseUrl = 'TU_URL_LOCAL'; // Ej: http://localhost:54321
static const supabaseAnonKey = 'TU_ANON_KEY';
```

### 5. Correr la Aplicación

```bash
flutter run
```

## 🔐 Seguridad y Arquitectura

Este proyecto no solo consume una API, sino que gestiona su propia infraestructura:

- **RLS (Row Level Security):** Se han definido políticas SQL para evitar que un usuario acceda a pedidos de otros o que un restaurante modifique datos de la competencia.
- **RPC (Remote Procedure Call):** La creación de pedidos se realiza mediante la función `crear_pedido(user_id, items, ...)`. Esto asegura que si la conexión falla a mitad del proceso, no se cree un pedido incompleto en la base de datos (Atomicidad).
- **Control de Acceso (RBAC):** El sistema valida roles (`cliente`, `restaurante`, `admin`) tanto en el backend (vía SQL) como en el frontend (vía Router Guards).

---
Desarrollado como proyecto de alta gama para demostración técnica y profesional. 🚀
