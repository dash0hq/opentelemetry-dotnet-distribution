# Configuration

The distribution is configured with environment variables only.
Every variable in the upstream [configuration reference](https://opentelemetry.io/docs/zero-code/dotnet/configuration/) works as documented there.
Only the default of `OTEL_PROPAGATORS` differs from upstream, see [Propagators](#propagators).
This page lists the variables that are needed most often.

## Installation directory

| Variable | Description |
| --- | --- |
| `OTEL_DOTNET_AUTO_HOME` | Absolute path to the extracted distribution directory. When it is not set, `instrument.sh` uses `$HOME/.otel-dotnet-auto`. We recommend setting it, before you source `instrument.sh`. |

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

## Propagators

| Variable | Description |
| --- | --- |
| `OTEL_PROPAGATORS` | Comma-separated list of propagators: `tracecontext`, `baggage`, `b3multi`, `b3`, and `xray`. The default is `tracecontext,baggage,xray`. Upstream's default is `tracecontext,baggage`. |

With the default, outgoing requests carry the AWS `X-Amzn-Trace-Id` header as well as the W3C `traceparent` header.
This keeps one trace across AWS load balancers, which read and write `X-Amzn-Trace-Id`.

When an incoming request carries both valid headers, the `X-Amzn-Trace-Id` context wins.
That can attach a span to the wrong parent when a proxy in front of the application writes a new `traceparent` but forwards an older `X-Amzn-Trace-Id` unchanged.
If spans are parented to the wrong service, go back to `traceparent` alone:

```sh
export OTEL_PROPAGATORS=tracecontext,baggage
```

An `X-Amzn-Trace-Id` header with only a `Root` field, which is what an AWS load balancer adds to a request that arrived without one, is ignored, and the `traceparent` context is kept.
The X-Ray context wins wherever `xray` is in the list, so reordering the list does not change which context is used.
Leaving `xray` out is the only way to make `traceparent` win.

With a configuration file (`OTEL_CONFIG_FILE`), the propagators come from the file's `propagator` section, and the default applies only when the file has no `propagator` section.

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
