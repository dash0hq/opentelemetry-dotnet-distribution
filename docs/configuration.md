# Configuration

The distribution is configured with environment variables only.
It uses the upstream configuration surface unchanged, so every variable in the upstream [configuration reference](https://opentelemetry.io/docs/zero-code/dotnet/configuration/) works as documented there.
This page lists the variables that are needed most often.

## Required

| Variable | Description |
| --- | --- |
| `OTEL_DOTNET_AUTO_HOME` | Absolute path to the extracted distribution directory. Set it before you source `instrument.sh`. |

## Service identity and resource attributes

| Variable | Description |
| --- | --- |
| `OTEL_SERVICE_NAME` | Sets the `service.name` resource attribute. The Dash0 operator sets it from the workload metadata. |
| `OTEL_RESOURCE_ATTRIBUTES` | Additional resource attributes as comma-separated `key=value` pairs. |

The distribution also adds the default upstream resource attributes, for example for the process, the host, and the OpenTelemetry SDK, and the `telemetry.distro.name` and `telemetry.distro.version` attributes.

## Export

| Variable | Description |
| --- | --- |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | Base URL of the OTLP endpoint. The Dash0 operator points it at the collector in the cluster. |
| `OTEL_EXPORTER_OTLP_PROTOCOL` | `http/protobuf` (default) or `grpc`. |
| `OTEL_EXPORTER_OTLP_HEADERS` | Additional OTLP headers, for example `Authorization=Bearer <token>` to export directly to Dash0. |
| `OTEL_TRACES_EXPORTER`, `OTEL_METRICS_EXPORTER`, `OTEL_LOGS_EXPORTER` | Exporter per signal. Set to `none` to turn off the export of one signal. |

## Instrumentations

All instrumentations are enabled by default.
Use the following variables to restrict them:

| Variable | Description |
| --- | --- |
| `OTEL_DOTNET_AUTO_TRACES_ENABLED_INSTRUMENTATIONS` | Comma-separated list of the trace instrumentations to enable. When it is not set, all are enabled. |
| `OTEL_DOTNET_AUTO_METRICS_ENABLED_INSTRUMENTATIONS` | The same, for metrics. |
| `OTEL_DOTNET_AUTO_LOGS_ENABLED_INSTRUMENTATIONS` | The same, for logs. |

The names of the instrumentations are listed in the upstream [instrumentation reference](https://opentelemetry.io/docs/zero-code/dotnet/instrumentations/).

## Turning off and troubleshooting

| Variable | Description |
| --- | --- |
| `OTEL_SDK_DISABLED` | Set to `true` to turn off the export of telemetry while the profiler stays loaded. |
| `OTEL_DOTNET_AUTO_LOG_DIRECTORY` | Directory for the diagnostic logs of the distribution itself. |
| `OTEL_LOG_LEVEL` | Level of the diagnostic logs: `none`, `error`, `warn`, `info` (default), or `debug`. |

To remove the instrumentation completely, start the application without the variables that `instrument.sh` sets.
