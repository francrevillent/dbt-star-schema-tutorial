# Proyecto DBT: Modelo de Estrella en Postgres

Este repositorio contiene el proyecto de formación en [DBT](https://www.getdbt.com/) orientado a la construcción de un modelo de estrella para Business Intelligence sobre una base de datos Postgres.

## Objetivo

El objetivo principal es aprender a utilizar DBT para transformar datos y construir un modelo de estrella, siguiendo buenas prácticas de modelado y gobierno de datos.

## Estructura del Proyecto

- **models/**: Contiene los modelos DBT organizados en capas BRONZE, SILVER y GOLD.
- **macros/**: Macros personalizadas para reutilizar lógica SQL.
- **analyses/**: Análisis adicionales en SQL.
- **seeds/**: Archivos CSV para cargar datos estáticos.
- **snapshots/**: Definiciones de snapshots para control de cambios en los datos.
- **docs/**: Documentación de las tablas y entidades del modelo.
- **dbt_packages/**: Paquetes DBT externos utilizados (dbt_utils, dbt_expectations, etc).
- **logs/** y **target/**: Archivos generados por DBT durante la ejecución.

## Instalación

1. Clona el repositorio.
2. Instala las dependencias indicadas en `packages.yml`.
3. Configura tu conexión en `profiles.yml`.

## Ejecución

Para ejecutar el proyecto, utiliza los siguientes comandos desde la raíz del proyecto:

```sh
dbt deps      # Instala los paquetes
dbt seed      # Carga los datos seed
dbt run       # Ejecuta los modelos
dbt test      # Ejecuta los tests
dbt docs serve # Levanta la documentación local
```

## Recursos de la Formación

La documentación y materiales de la formación están disponibles en:  
[https://datamanagement.es/category/dbt-bigdata-datamodelling-datagovernance/](https://datamanagement.es/category/dbt-bigdata-datamodelling-datagovernance/)

## Contacto

Para dudas o sugerencias, contacta con [fran@datamanagement.es](mailto:fran@datamanagement.es).

---

¡Feliz aprendizaje con DBT y modelado de datos!