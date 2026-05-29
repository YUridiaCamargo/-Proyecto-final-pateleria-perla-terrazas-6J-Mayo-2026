# 🎂 Pastelería Pro
### *La plataforma de repostería y gestión comercial más dulce, potente y elegante.*

[![Flutter Version](https://img.shields.io/badge/Flutter-%5E3.11.5-blue.svg?style=for-the-badge&logo=flutter)](https://flutter.dev)
[![Firebase Support](https://img.shields.io/badge/Firebase-Core%20%7C%20Auth%20%7C%20Firestore-orange.svg?style=for-the-badge&logo=firebase)](https://firebase.google.com)
[![Platform Support](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-lightgrey.svg?style=for-the-badge)](https://flutter.dev)

**Pastelería Pro** es una aplicación multiplataforma moderna de nivel empresarial desarrollada en **Flutter** e integrada en tiempo real con **Firebase**. Está diseñada con un enfoque híbrido de doble rol: ofrece una experiencia de compra premium, intuitiva y visualmente espectacular para los **Clientes**, y un robusto panel de control y administración empresarial (Dashboard) en tiempo real para los **Administradores** del negocio.

---

## 📸 Capturas e Interfaz Visual

La aplicación implementa las directrices de **Material 3** combinadas con una identidad de marca pastel y premium de alta repostería:

| Rol Cliente (Shop Experience) | Rol Administrador (Dashboard & POS) |
|:---:|:---:|
| Catálogo dinámico con filtro de categorías, carrito interactivo y detalles de producto enriquecidos. | Dashboard de control de ventas, ABM de productos, gestión de categorías, listado de usuarios y seguimiento de pedidos. |

### 🎨 Paleta de Colores Curada
*   **Rosa Pastel Dulce (`#E8A0B4`)**: Color primario, transmite calidez, artesanía y dulzura.
*   **Lila Pastel Místico (`#C9A8E0`)**: Color secundario, para detalles, acentos y realces visuales.
*   **Crema Suave Orgánico (`#FDF6F0`)**: Fondo del lienzo que descansa la vista y potencia las fotos de repostería.
*   **Chocolate Profundo (`#4A2C2A`)**: Color de tipografía que asegura una legibilidad perfecta con un toque premium.

---

## ✨ Características Principales

### 🛍️ Para el Cliente (Experiencia de Compra)
*   **Catálogo Interactivo**: Tarjetas de productos diseñadas meticulosamente con efectos de sombreado, carga asíncrona mediante *Shimmers* y transiciones fluidas.
*   **Filtros por Categoría**: Navegación ágil por tipo de dulce (Pasteles, Cupcakes, Galletas, etc.).
*   **Detalles del Producto**: Información extendida, control de stock disponible en vivo e imágenes en caché.
*   **Carrito de Compras**: Cálculo dinámico del total, control intuitivo de cantidades con límites físicos de stock e inserción de notas especiales.
*   **Mis Pedidos (Seguimiento Real-time)**: Historial completo de compras con actualización dinámica del estado de preparación:
    $$\text{Pendiente} \rightarrow \text{Preparando} \rightarrow \text{Listo para Retirar} \rightarrow \text{Entregado}$$
*   **Perfil Editable**: Gestión de datos de contacto (nombre, teléfono y dirección de entrega).

### 📊 Para el Administrador (Consola de Gestión)
*   **Panel Central (Dashboard)**: Resumen interactivo para monitorear el estado del negocio al instante.
*   **ABM Completo de Productos**: Crear, editar y suspender productos, con control de stock y asignación de imágenes.
*   **ABM de Categorías**: Organización y estructuración ágil de la clasificación del menú pastelero.
*   **Gestor de Pedidos en Tiempo Real**: Cambiar el estado de los pedidos de los clientes con un solo toque y filtrar de forma instantánea.
*   **Control de Usuarios**: Visualización de los usuarios registrados con capacidad para asignar o revocar permisos de administrador.

---

## 🛠️ Tecnologías y Librerías

El ecosistema tecnológico ha sido seleccionado bajo estándares de alto rendimiento y escalabilidad:

*   **SDK**: [Flutter & Dart](https://flutter.dev/) (Material 3).
*   **Gestión de Estado**: [Provider](https://pub.dev/packages/provider) para una arquitectura reactiva, ligera y eficiente.
*   **Autenticación**: [Firebase Auth](https://pub.dev/packages/firebase_auth) con validación y manejo de sesiones.
*   **Base de Datos NoSQL**: [Cloud Firestore](https://pub.dev/packages/cloud_firestore) para persistencia y sincronización de datos offline/online instantánea.
*   **Diseño y Tipografía**: [Google Fonts](https://pub.dev/packages/google_fonts) cargando dinámicamente las fuentes *Nunito* y *Playfair Display*.
*   **Componentes Visuales**:
    *   [shimmer](https://pub.dev/packages/shimmer) para estados de carga profesionales.
    *   [cached_network_image](https://pub.dev/packages/cached_network_image) para rendimiento extremo de imágenes.
    *   [image_picker](https://pub.dev/packages/image_picker) para captura de fotos de pasteles desde cámara o galería.

---

## 📂 Estructura del Proyecto

El código está estructurado siguiendo los principios de la **arquitectura limpia** y la **cohesión de carpetas**:

```text
lib/
├── firebase_options.dart   # Configuración de inicialización de entornos Firebase
├── main.dart               # Punto de entrada de la app, temas visuales y ruteo dinámico
│
├── models/                 # Modelos de datos fuertemente tipados
│   ├── categoria_model.dart
│   ├── producto_model.dart
│   ├── usuario_model.dart
│   ├── pedido_model.dart
│   └── item_carrito_model.dart
│
├── providers/              # Lógica de negocio y control del estado global de la app
│   ├── auth_provider.dart
│   ├── productos_provider.dart
│   ├── carrito_provider.dart
│   ├── pedidos_provider.dart
│   └── usuarios_provider.dart
│
├── screens/                # Vistas e interfaces de usuario organizadas por roles
│   ├── auth/               # Registro y Login
│   ├── cliente/            # Tienda, Detalle, Carrito, Pedidos y Perfil
│   └── admin/              # Dashboard, Productos, Categorías, Pedidos y Usuarios
│
├── services/               # Clases de servicio independientes para Firebase/APIs
│   └── firebase_service.dart
│
└── utils/                  # Herramientas de formateo, colores y carga de datos semilla
    ├── colores.dart
    └── datos_iniciales.dart
```

---

## ⚙️ Configuración y Puesta en Marcha

Sigue estos sencillos pasos para compilar y ejecutar el proyecto en tu entorno local:

### 1. Prerrequisitos
Asegúrate de tener instalado en tu computadora:
*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (Versión 3.x recomendada).
*   Un IDE como [VS Code](https://code.visualstudio.com/) o [Android Studio](https://developer.android.com/studio).
*   Dispositivo físico o emulador (Android, iOS) configurado, o soporte de navegadores para Web.

### 2. Clonación e Instalación
Clona el repositorio e instala las dependencias del archivo `pubspec.yaml`:
```bash
# Clonar el proyecto
git clone https://github.com/tu-usuario/pasteleria_pro.git

# Entrar al directorio
cd pasteleria_pro

# Instalar dependencias
flutter pub get
```

### 3. Configurar Firebase (Opcional - La App soporta datos locales por defecto)
Si deseas conectar tu propia base de datos Firebase:
1. Instala el Firebase CLI e inicia sesión: `npm install -g firebase-tools && firebase login`.
2. Instala FlutterFire CLI: `dart pub global activate flutterfire_cli`.
3. Ejecuta la configuración interactiva en la raíz de tu proyecto:
   ```bash
   flutterfire configure
   ```
4. Selecciona tu proyecto o crea uno nuevo. Esto regenerará de manera automática el archivo `lib/firebase_options.dart` y vinculará las aplicaciones de Android, iOS, Web y macOS.

### 4. Reglas de Seguridad de Firestore
Para proteger y blindar tu base de datos en producción, ve a la consola de Firebase -> Firestore -> Rules y copia las siguientes reglas declaradas en el proyecto:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Helper para identificar si el usuario es administrador
    function esAdmin() {
      return request.auth != null &&
             get(/databases/$(database)/documents/usuarios/$(request.auth.uid)).data.esAdmin == true;
    }

    // USUARIOS: Acceso total al propio o rol Admin
    match /usuarios/{uid} {
      allow read: if request.auth != null && (request.auth.uid == uid || esAdmin());
      allow write: if request.auth != null && (request.auth.uid == uid || esAdmin());
      allow create: if request.auth != null;
    }

    // PRODUCTOS y CATEGORÍAS: Lectura pública, escritura privada para Admin
    match /productos/{id} {
      allow read: if true;
      allow write: if esAdmin();
    }
    match /categorias/{id} {
      allow read: if true;
      allow write: if esAdmin();
    }

    // PEDIDOS: Control de pertenencia o rol Admin
    match /pedidos/{id} {
      allow read: if request.auth != null && (resource.data.usuarioId == request.auth.uid || esAdmin());
      allow create: if request.auth != null;
      allow update, delete: if esAdmin() || (request.auth != null && resource.data.usuarioId == request.auth.uid);
    }
  }
}
```

### 5. Semilla de Datos Iniciales (Seed Data)
El proyecto incluye un script inteligente en `lib/utils/datos_iniciales.dart`. Cuando la aplicación se inicializa por primera vez, **creará automáticamente una categoría y catálogo de pasteles, cupcakes y galletas iniciales en tu Firestore**, además de preparar el documento de administrador en la colección `usuarios`.

---

## 🔑 Credenciales de Prueba por Defecto

Para probar todas las funciones inmediatamente en tu servidor configurado, puedes iniciar sesión utilizando las siguientes credenciales pre-cargadas por el sistema:

### 👑 Perfil Administrador (Acceso Completo al Panel de Control)
*   **Correo Electrónico**: `admin@pasteleria.com`
*   **Contraseña**: `Admin123!`

*(Nota: Asegúrate de crear primero la cuenta en Firebase Authentication con dicho correo y clave para que el script `datos_iniciales.dart` enlace su documento Firestore de forma exitosa).*

---

## 📱 Compilación y Ejecución
Para arrancar el proyecto en tu emulador o dispositivo físico favorito, ejecuta:

```bash
# Ejecutar en modo desarrollo
flutter run

# Generar instalador para Android (APK)
flutter build apk --split-per-abi

# Generar versión Web lista para desplegar
flutter build web
```

---

## 🤝 Contribuciones e Ideas
¡Las contribuciones, problemas reportados (issues) y solicitudes de características (feature requests) son súper bienvenidos! Siéntete libre de revisar la sección de [issues](https://github.com/tu-usuario/pasteleria_pro/issues) si quieres contribuir a mejorar este delicioso sistema de gestión de pastelerías.

Hecho con ❤️ y mucha azúcar por el equipo de desarrollo.
