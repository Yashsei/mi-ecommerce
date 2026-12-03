# mi-ecommerce

Plataforma de comercio electrónico para una tienda de bolsas y accesorios de tela (tote bags, neceseres, fundas para libros y fundas para Kindle). Incluye una **app móvil** para los clientes, un **panel de administración** para el dueño de la tienda y un **servidor (API REST)** que conecta ambos con la base de datos.

Proyecto de la materia Aplicaciones Móviles, Instituto Tecnológico de Mérida (2026).

## Funciones

**Panel de administración**
- Categorías, subcategorías, tipos de tela y variantes (por ejemplo, colores).
- Productos con imágenes, precio, oferta y existencias.
- Cupones de descuento (fijo o porcentaje) con vigencia, compra mínima y alcance por categoría, subcategoría o producto.
- Posters promocionales para el carrusel de la app.
- Pedidos y notificaciones.

**App móvil**
- Catálogo con categorías, carrusel de posters y cuadrícula de productos.
- Detalle de producto, favoritos y carrito de compras.
- Aplicación de cupones y consulta de pedidos.
- Inicio de sesión con correo y contraseña, y con Google (Supabase).

**Servidor**
- API REST con Node.js, Express y MongoDB Atlas (Mongoose).
- Subida y publicación de imágenes.
- Validación de cupones y verificación de la sesión de Google contra Supabase.

## Tecnologías

- Flutter y Dart (app y panel)
- Node.js, Express y Mongoose (servidor)
- MongoDB Atlas (base de datos)
- Supabase Auth con Google OAuth (inicio de sesión)
- Stripe y OneSignal (pagos y notificaciones, ver [Estado del proyecto](#estado-del-proyecto))

## Estructura del repositorio

```
mi-ecommerce/
├── server_side/
│   └── online-store-api/   # API REST (Node.js + Express + MongoDB)
├── admin_panel/            # Panel de administración (Flutter)
└── flutter_app/            # App móvil de la tienda (Flutter)
```

## Requisitos

- [Node.js](https://nodejs.org/) 18 o superior
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (ejecuta `flutter doctor` para verificarlo)
- Una cuenta gratuita de [MongoDB Atlas](https://www.mongodb.com/cloud/atlas), con tu IP permitida en **Network Access**
- Un proyecto de [Supabase](https://supabase.com/) con el proveedor de Google activado (solo para el inicio de sesión con Google)
- Para ejecutar el panel como app de Windows: Visual Studio con la carga de trabajo "Desarrollo para el escritorio con C++". Si no, usa Chrome.

## Instalación

### 1. Servidor

```bash
cd server_side/online-store-api
npm install
```

Crea el archivo `.env` a partir del ejemplo y llena tus valores (ver [Variables de entorno](#variables-de-entorno)):

```bash
cp .env.example .env        # en Windows: copy .env.example .env
```

Inicia el servidor:

```bash
npm run dev                 # con nodemon; si no tienes ese script: node index.js
```

En la terminal debe aparecer `Server running on port 3000` y `Connected to Database`. Al abrir `http://localhost:3000` se ve el mensaje `API working successfully`.

### 2. Panel de administración

En `lib/utility/constants.dart` revisa que la dirección del servidor sea:

```dart
const MAIN_URL = 'http://localhost:3000';
```

Luego:

```bash
cd admin_panel
flutter pub get
flutter run -d chrome       # o: flutter run -d windows
```

### 3. App móvil

En `lib/utility/constants.dart` configura:

```dart
const SERVER_URL = 'http://10.0.2.2:3000';      // emulador de Android
// const SERVER_URL = 'http://IP_DE_TU_PC:3000'; // celular físico en la misma red Wi-Fi
const SUPABASE_URL = 'https://TU_PROYECTO.supabase.co';
const SUPABASE_ANON_KEY = 'TU_CLAVE_PUBLICA';
```

Para un celular físico, obtén la IP de tu PC con `ipconfig` y permite el tráfico `http` en desarrollo agregando `android:usesCleartextTraffic="true"` a la etiqueta `<application>` de `android/app/src/main/AndroidManifest.xml`.

```bash
cd flutter_app
flutter pub get
flutter run
```

## Variables de entorno

Archivo `.env` del servidor (usa `.env.example` como plantilla; **nunca subas el `.env` real al repositorio**):

| Variable | Descripción |
|---|---|
| `MONGO_URL` | Cadena de conexión de MongoDB Atlas |
| `PORT` | Puerto del servidor (por ejemplo, `3000`) |
| `SUPABASE_URL` | URL del proyecto de Supabase |
| `SUPABASE_ANON_KEY` | Clave pública (anon / publishable) de Supabase |
| `STRIPE_SECRET_KEY` | Clave secreta de Stripe |
| `STRIPE_PUBLISHABLE_KEY` | Clave pública de Stripe |
| `RAZORPAY_API_KEY` | Clave de Razorpay (opcional) |
| `ONE_SIGNAL_APP_ID` | ID de la app en OneSignal |
| `ONE_SIGNAL_REST_API_KEY` | Clave REST de OneSignal |

## Inicio de sesión con Google

1. En Google Cloud crea un cliente OAuth de tipo **Web application** y agrega como URI de redirección la *Callback URL* que muestra Supabase (`https://TU_PROYECTO.supabase.co/auth/v1/callback`).
2. En Supabase, en **Authentication > Providers > Google**, activa el proveedor y pega el *Client ID* y el *Client Secret*.
3. En **Authentication > URL Configuration**, agrega la URL de retorno de la app: `io.supabase.miecommerce://login-callback/`.
4. En `AndroidManifest.xml` de la app, registra ese mismo esquema (`io.supabase.miecommerce`) y host (`login-callback`) en un `intent-filter`.

## Estado del proyecto

- Los pagos con Stripe y las notificaciones con OneSignal están integrados en el código, pero **no se pudieron probar**.
- Cada producto admite un solo tipo de variante (por ejemplo, color).
- El botón de inicio de sesión con Apple es solo visual.

## Créditos

- El proyecto sigue el curso en video **Flutter ECommerce App with Admin Panel**, del canal Rapid Flutter, que sirve de base para la arquitectura (API en Node.js/MongoDB, panel y app en Flutter).
- Como referencia de consulta se usó [NexaraCart](https://github.com/Mahmud0808/NexaraCart), una implementación pública del mismo curso.
- Adaptaciones propias: catálogo de bolsas con tipos de tela y variantes de color, ajustes de interfaz e inicio de sesión con Google mediante Supabase.

## Autor

Rodrigo Arturo Gonzalez Manrique ([@Yashsei](https://github.com/Yashsei))