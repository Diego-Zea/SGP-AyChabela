# SGP Ay Chabela - Sistema de Gestión de Pedidos

Aplicación web para gestionar la atención del restaurante **Ay Chabela**: control de acceso por roles, carta de platos, administración de usuarios, estado de mesas, registro de pedidos, panel de cocina, inventario de insumos con recetas por plato y reportes de ventas exportables a Excel.

Proyecto integrador del curso **Herramientas de Desarrollo** – Universidad Tecnológica del Perú.

## Enlaces

| Recurso | Enlace |
|---|---|
| Repositorio | https://github.com/Diego-Zea/SGP-AyChabela |
| Aplicación desplegada | https://sgp-aychabela-production.up.railway.app |
| Imagen publicada | https://github.com/users/Diego-Zea/packages/container/package/sgp-aychabela |
| Tablero de trabajo | https://github.com/users/Diego-Zea/projects/1 |
| Registro de incidencias | https://github.com/Diego-Zea/SGP-AyChabela/issues?q=label%3AIncidencia |

## Integrantes

| Integrante | Rol en el equipo |
|---|---|
| Diego Zea | Responsable de repositorio |
| Ruben Eufracio | Responsable funcional |
| Daysi Galvez | Responsable de calidad y documentación |

## Problema

El restaurante Ay Chabela registra los pedidos de sus clientes de forma manual, lo que genera errores al tomar las órdenes, demoras en la comunicación entre el salón y la cocina, y dificultad para controlar la carta de platos y el personal que atiende. Se requiere un sistema web que permita gestionar usuarios con distintos roles, administrar los platos disponibles, registrar pedidos, dar seguimiento a su preparación en cocina, controlar el stock de insumos y obtener reportes de lo vendido.

## Tecnologías

- Java 8 (Servlets y JSP)
- Apache Tomcat 9
- MySQL 8 con procedimientos almacenados
- NetBeans 17 (proyecto Ant)
- Docker para el empaquetado de la aplicación
- GitHub Actions para integración y entrega continuas

## Arquitectura

La aplicación sigue una arquitectura por capas. Cada capa conoce únicamente a la siguiente, de modo que un cambio en la base de datos no obliga a tocar las vistas.

| Capa | Paquete o carpeta | Responsabilidad |
|---|---|---|
| Presentación | `web/` | Páginas JSP: formularios, tablas y menú |
| Control | `src/java/servlets` | Reciben la petición, validan el acceso y eligen la vista |
| Negocio | `src/java/capaNegocio` | Reglas del dominio y validaciones |
| Datos | `src/java/capaDatos` | Acceso a MySQL mediante procedimientos almacenados |
| Entidades | `src/java/capaEntidad` | Objetos del dominio |
| Utilidades | `src/java/util` | Generación de archivos Excel |

Toda la lógica de base de datos vive en procedimientos almacenados: las clases DAO solo los invocan y traducen el resultado a objetos. Eso mantiene las consultas en un único lugar y permite cambiarlas sin recompilar la aplicación.

El control de acceso por roles está centralizado en la clase `servlets.Acceso`. Cada servlet consulta ahí si el usuario puede entrar, y las vistas consultan lo mismo para decidir qué opciones mostrar. Es también la única clase cubierta por pruebas automáticas, porque un error en ella no produce un fallo visible sino un problema de seguridad silencioso.

El generador de reportes en Excel (`util.ExcelBuilder`) construye archivos `.xlsx` válidos usando solo la librería estándar de Java, sin dependencias externas.

## Flujo de trabajo del equipo

Ningún cambio llega a `main` sin pasar por una rama, un Pull Request, el pipeline y la revisión de un compañero.

```mermaid
flowchart LR
    A[Issue en el tablero] --> B[Rama feature/ o fix/]
    B --> C[Commits pequenos]
    C --> D[Pull Request]
    D --> E{Pipeline CI}
    E -->|rojo| C
    E -->|verde| F[Revision de un companero]
    F -->|pide cambios| C
    F -->|aprobado| G[Merge commit a main]
    G --> H[Pipeline CD publica la imagen]
    H --> I[Despliegue en la nube]
    G --> J[El issue se cierra solo]
```

Convenciones que sigue el equipo:

- Ramas con prefijo según su propósito: `feature/`, `fix/`, `refactor/`, `chore/` o `docs/`
- Un commit por cambio, con mensaje en español y en infinitivo
- Todo Pull Request lleva revisor asignado y al menos un comentario de línea
- Un Pull Request con el pipeline en rojo no se revisa
- Siempre se fusiona con *merge commit*, nunca con *squash*, para conservar la autoría de cada integrante
- Cada Pull Request declara el issue que resuelve, de modo que la plataforma registra la relación entre la tarea y el código

## Herramientas utilizadas

| Herramienta | Para qué se usó |
|---|---|
| Git y GitHub | Control de versiones, ramas por funcionalidad y Pull Requests con revisión |
| GitHub Projects | Tablero de tareas e incidencias con responsable y estado |
| GitHub Issues | Registro de incidencias con trazabilidad al commit que las resolvió |
| GitHub Actions | Integración continua y publicación automática de la imagen |
| JUnit | Pruebas del control de acceso por roles, ejecutadas en cada cambio |
| Docker | Empaquetado de la aplicación junto con su servidor |
| GitHub Container Registry | Registro donde se publica cada versión de la imagen |
| Railway | Plataforma de ejecución del contenedor y de la base de datos |
| NetBeans 17 y Tomcat 9 | Entorno de desarrollo y servidor de aplicaciones |
| MySQL Workbench | Diseño de la base de datos y de los procedimientos almacenados |

## Requisitos

- JDK 8 o superior
- Apache Tomcat 9 registrado en NetBeans
- MySQL Server 8

## Instalación y ejecución

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/Diego-Zea/SGP-AyChabela.git
   ```
2. Ejecutar en MySQL los siete scripts de la carpeta `database/` **en orden**, del `01_usuarios_login.sql` al `07_reportes.sql`. El primero crea la base de datos `aychabela`.
3. Abrir el proyecto en NetBeans, seleccionar Tomcat 9 como servidor y ejecutar con **Run**.
4. Ingresar con uno de los usuarios de prueba.

No hace falta editar ningún archivo de código: la conexión usa `localhost`, `root` y `root` por defecto. Si tu MySQL local usa otras credenciales, defínelas como variables de entorno (ver más abajo).

### Usuarios de prueba

| Usuario | Contraseña | Módulos a los que accede |
|---|---|---|
| `admin` | `admin123` | Todos |
| `mesero` | `mesero123` | Platos, Pedidos, Mesas |
| `cocina` | `cocina123` | Platos, Pedidos, Cocina, Insumos |

## Ejecutar con Docker

La aplicación se empaqueta en una imagen que incluye Tomcat y no requiere instalar NetBeans ni el servidor:

```bash
docker build -t aychabela .

docker run -p 8080:8080 \
  -e DB_HOST=mi-servidor \
  -e DB_NAME=aychabela \
  -e DB_USER=usuario \
  -e DB_PASSWORD=*** \
  aychabela
```

También puede descargarse la imagen ya publicada:

```bash
docker pull ghcr.io/diego-zea/sgp-aychabela:latest
```

### Variables de entorno

Los datos de conexión se leen del entorno para poder desplegar en distintos servidores sin modificar el código ni guardar contraseñas en el repositorio. Si una variable no está definida, se usa el valor local.

| Variable | Por defecto | Para qué |
|---|---|---|
| `DB_HOST` | `localhost` | Servidor de MySQL |
| `DB_PORT` | `3306` | Puerto |
| `DB_NAME` | `aychabela` | Base de datos |
| `DB_USER` | `root` | Usuario |
| `DB_PASSWORD` | `root` | Contraseña |

## Integración y entrega continuas

El repositorio tiene dos flujos automatizados en GitHub Actions:

**Integración continua** (`.github/workflows/ci.yml`) — se ejecuta en cada push a `main` y en cada Pull Request. Compila los archivos Java del proyecto, ejecuta las pruebas unitarias del control de acceso por roles y verifica los scripts de base de datos. Un Pull Request no se revisa hasta que este flujo está en verde.

**Entrega continua** (`.github/workflows/cd.yml`) — se ejecuta al integrar cambios en `main`. Construye la imagen de la aplicación a partir del `Dockerfile` y la publica en el registro de contenedores de GitHub con dos etiquetas: `latest` y el identificador del commit, de modo que cada versión publicada es rastreable hasta el código que la originó.

### Pruebas

Las pruebas unitarias están en `test/pruebas/` y cubren `Acceso.tieneRol`, el método que decide qué módulos ve cada rol. Son siete casos, de los cuales tres comprueban que ante datos incompletos el acceso se niegue en lugar de concederse. Las ejecuta el flujo de integración continua en cada cambio.

## Estructura

```
.github/workflows/    Flujos de integración y entrega continuas
database/             Scripts SQL numerados (01 a 07)
src/java/capaEntidad  Clases de dominio
src/java/capaDatos    Acceso a datos (DAO)
src/java/capaNegocio  Reglas de negocio
src/java/servlets     Controladores y control de acceso
src/java/util         Generación de archivos Excel
test/pruebas/         Pruebas unitarias
web/                  Vistas JSP y estilos
Dockerfile            Empaquetado de la aplicación
```

## Estado del proyecto

**Proyecto final – completado**

| Módulo | Estado |
|---|---|
| Inicio y cierre de sesión | Terminado |
| Gestión de platos | Terminado |
| Gestión de usuarios | Terminado |
| Gestión de mesas | Terminado |
| Registro y seguimiento de pedidos | Terminado |
| Panel de cocina | Terminado |
| Inventario de insumos y recetas | Terminado |
| Reportes con exportación a Excel | Terminado |

El proyecto se construyó en cuatro entregas: APF1 (sesión, platos y usuarios), APF2 (mesas, pedidos y control de acceso centralizado), APF3 (cocina, insumos, recetas, gestión de incidencias, integración y entrega continuas, y despliegue en la nube) y la entrega final (interfaz de mesas, reportes y documentación).
