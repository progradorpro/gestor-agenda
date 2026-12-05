# 📅 Gestor de Agenda – Flutter + Clean Architecture + Neon

Aplicación móvil y web en **Flutter** para organizar eventos en un calendario. Los datos se guardan en **Neon (PostgreSQL serverless)** a través de una **API REST en FastAPI** desplegada en **Vercel**. El código sigue **Clean Architecture**, maneja el estado con **flutter_bloc**, inyecta dependencias con **get_it** y se trabajó con **GitFlow**.

## 🔗 Enlaces de despliegue
| Recurso | URL |
| :--- | :--- |
| 🌐 App web (GitHub Pages) | https://progradorpro.github.io/gestor-agenda/ |
| ⚙️ API REST (Vercel) | `https://gestor-agenda-api-topaz.vercel.app` |
| 📖 Documentación de la API (Swagger) | `https://gestor-agenda-api-topaz.vercel.app/docs` |

## ✨ Funcionalidades
- 📆 **Calendario mensual interactivo** con puntos de color en los días que tienen eventos.
- ➕ **Crear**, ✏️ **editar** y 🗑️ **eliminar** eventos (tocar la tarjeta para editar, deslizar a la izquierda para eliminar).
- 🏷️ **Categorías** con color: Trabajo, Estudio, Personal, Salud y Otro.
- ✅ **Validaciones** en la app y en la API: título obligatorio y hora de fin posterior a la de inicio.
- 📶 **Caché local**: si se pierde la conexión, se siguen mostrando los últimos datos.
- 🌓 Tema **claro y oscuro**, interfaz en **español** y diseño adaptable (en pantallas anchas, calendario y lista lado a lado).

## 👥 Equipo, ramas y responsabilidades
El equipo está conformado por un solo aprendiz, que asumió los cinco roles de la guía:

| Rol | Rama | Responsabilidad técnica | Aprendiz |
| :--- | :--- | :--- | :--- |
| 1. Tech Lead / DevOps | `develop` & `release/*` | Configuración del repositorio, revisión de PR, esquema SQL en Neon, CI/CD y despliegues | Jose Fernando Morales |
| 2. Backend & Data Engineer | `feature/neon-datasource` | Tablas en Neon, API REST con FastAPI, `data/datasources`, `data/models` y repositorio | Jose Fernando Morales |
| 3. Domain Architect | `feature/domain-layer` | Entidades (`Evento`, `Categoria`, `Hora`), contrato del repositorio y casos de uso | Jose Fernando Morales |
| 4. UI/UX & Core Widgets | `feature/ui-components` | `ThemeData`, calendario interactivo, `EventoCard`, `CustomInput` y demás widgets | Jose Fernando Morales |
| 5. State & Integration Dev | `feature/presentation-logic` | `AgendaBloc`, páginas (`HomePage`, `FormPage`) e inyección de dependencias con `get_it` | Jose Fernando Morales |

GitHub: [@progradorpro](https://github.com/progradorpro)

## 🏛️ Arquitectura
```
lib/
├── core/
│   ├── constants/        # URL de la API (API_URL) y rutas
│   ├── errors/           # Excepciones (ServerException...) y Failures
│   ├── network/          # ApiClient (http): JSON, tiempos de espera y errores
│   ├── theme/            # ThemeData claro y oscuro
│   └── utils/            # Formato de fechas, colores y validadores
├── features/
│   └── planner/
│       ├── data/
│       │   ├── datasources/   # Remota (API/Neon) y local (caché en memoria)
│       │   ├── models/        # EventoModel y CategoriaModel (fromJson / toJson)
│       │   └── repositories/  # AgendaRepositoryImpl
│       ├── domain/
│       │   ├── entities/      # Evento, Categoria, Hora (Dart puro)
│       │   ├── repositories/  # AgendaRepository (contrato abstracto)
│       │   └── usecases/      # CrearEvento, ActualizarEvento, EliminarEvento, ListarEventos, ObtenerCategorias
│       └── presentation/
│           ├── bloc/          # AgendaBloc (eventos y estados)
│           ├── pages/         # HomePage y FormPage
│           └── widgets/       # CalendarioAgenda, EventoCard, CustomInput, CategoriaSelector...
├── injection_container.dart   # get_it
└── main.dart
backend/                       # API REST (FastAPI) para Vercel
sql/schema.sql                 # Esquema de la base de datos en Neon
test/                          # Pruebas de modelos, casos de uso, BLoC y widgets
```

**Flujo:** `UI → AgendaBloc → Caso de uso → AgendaRepository (contrato) ← AgendaRepositoryImpl → RemoteDataSource → API FastAPI → Neon`.

## 🗄️ Base de datos (Neon)
Tablas `categorias` y `eventos` (relación 1 a muchos). El script está en [`sql/schema.sql`](sql/schema.sql). La API también crea las tablas sola la primera vez que se conecta, así que ejecutar el script es opcional.

## ⚙️ API REST
| Método | Endpoint | Descripción |
| :--- | :--- | :--- |
| GET | `/api/health` | Estado de la API y de la conexión con Neon |
| GET | `/api/categorias` | Lista de categorías |
| GET | `/api/eventos?desde=&hasta=` | Lista de eventos (filtro opcional por fechas) |
| GET | `/api/eventos/{id}` | Detalle de un evento |
| POST | `/api/eventos` | Crear evento |
| PUT | `/api/eventos/{id}` | Actualizar evento |
| DELETE | `/api/eventos/{id}` | Eliminar evento |

## 🚀 Ejecución local
**Requisitos:** Flutter 3.47 o superior, Python 3.10 o superior y una base de datos en Neon.

### 1. API
```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate          # En Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env               # Pega tu DATABASE_URL de Neon en .env
uvicorn app:app --reload           # http://localhost:8000/docs
```

### 2. App
```bash
flutter pub get
flutter run -d chrome                                          # usa http://localhost:8000
flutter run --dart-define=API_URL=http://10.0.2.2:8000         # emulador Android
flutter run --dart-define=API_URL=https://TU-API.vercel.app    # contra la API desplegada
flutter test
```

### 3. APK
```bash
flutter build apk --release --dart-define=API_URL=https://TU-API.vercel.app
```

## ☁️ Despliegue
1. **Neon + Vercel (API):** en [vercel.com/new](https://vercel.com/new) importa este repositorio y en **Root Directory** escribe `backend`. Después, en el proyecto: **Storage → Neon → Create**. Esto crea la base de datos y la variable `DATABASE_URL`. Haz **Redeploy**. Prueba con `https://TU-API.vercel.app/api/health`.
2. **GitHub Pages (web):** en el repositorio, **Settings → Secrets and variables → Actions → Variables**, crea `API_URL` con la URL de Vercel. En **Settings → Pages** elige **Source: GitHub Actions**. Cada push a `main` ejecuta [`deploy-web.yml`](.github/workflows/deploy-web.yml).

## 🌿 Reglas de GitFlow aplicadas
- Sin push directo a `main` ni a `develop`: todo entra por Pull Request.
- Cada funcionalidad nace de `develop` como `feature/nombre-tarea`.
- Al terminar la fase se crea `release/v1.0.0`, se fusiona a `main` y se etiqueta `v1.0.0`.
- Commits con [Conventional Commits](https://www.conventionalcommits.org/es/v1.0.0/) (`feat:`, `fix:`, `docs:`, `ci:`, `test:`).

---
Análisis y Desarrollo de Software (ADSO) – SENA, Ficha 3312824.
