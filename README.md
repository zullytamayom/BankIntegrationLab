# BankIntegrationLab

Laboratorio de simulación de transferencias bancarias inmediatas (COP y USD) orientado a practicar patrones de integración, trazabilidad, idempotencia, mensajería asíncrona, pruebas y despliegue[cite: 4, 5].

> **Aviso:** Proyecto académico y de portafolio con datos sintéticos y sin afiliación con Bancolombia[cite: 5]. No certifica cumplimiento regulatorio ni normativo (como la Ley 1581 de 2012)[cite: 5].

## Arquitectura y flujo

El flujo simula la interacción entre capas de un sistema bancario:

1. **Portal de operaciones (`portal-operaciones-angular`)**: interfaz web en Angular para iniciar transferencias, consultar su estado y ejecutar pruebas de caos[cite: 6, 24, 25, 26].
2. **Gateway / mediación (`mediation-gateway-node`)**: servicio en Node.js con Express que valida contratos, gestiona `X-Correlation-ID` y `Idempotency-Key`, aplica control de tasa/API key, enmascara datos sensibles en logs y reenvía al core[cite: 21, 22, 23].
3. **Core de integración (`integration-core-java`)**: microservicio en Java 21 y Spring Boot que valida reglas de negocio, garantiza idempotencia, registra movimientos en partida doble (`ledger_entries`), persiste eventos (`outbox_events`) y deja traza inmutable (`audit_log`)[cite: 4, 7, 11, 16, 17].
4. **Persistencia y mensajería**: PostgreSQL 16 (gestionado con migraciones de Flyway), Redis y RabbitMQ (con reintentos y *Dead Letter Queue* `transfers.dlq`)[cite: 5, 7, 11, 18, 33].

### Diagramas y documentación

* `docs/01-ARQUITECTURA-Y-FLUJOS.md`: arquitectura, contratos y flujos de secuencia[cite: 6].
* `docs/02-RUNBOOK-OPERACION-STANDBY.md`: operación, diagnóstico, despliegue y *rollback*[cite: 6].
* `docs/img/01-arquitectura-referencia.png`
* `docs/img/02-mer-conceptual.png`
* `docs/img/03-mer-logico.png`

## Estructura del repositorio

* `integration-core-java/`: microservicio en Java 21 + Spring Boot con migraciones Flyway[cite: 6, 11].
* `mediation-gateway-node/`: capa de mediación en Node.js + Express[cite: 6, 21].
* `portal-operaciones-angular/`: portal web en Angular[cite: 6, 24].
* `infra/`: configuración de infraestructura, scripts y notas/scripts para nube[cite: 6].
* `tests/k6/`: pruebas de carga y rendimiento[cite: 6, 31].
* `docs/`: documentación técnica y diagramas[cite: 3, 6].

## Ejecución local

1. Copia el archivo de variables de entorno de ejemplo y ajusta valores locales (sin usar secretos reales en Git):
   ```bash
   cp .env.example .env