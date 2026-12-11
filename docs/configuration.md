# Configuration

The distribution is configured with environment variables, or with a [configuration file](#configuration-file).
Every variable in the upstream [configuration reference](https://opentelemetry.io/docs/zero-code/dotnet/configuration/) works as documented there.
Only the defaults of `OTEL_PROPAGATORS` and `OTEL_TRACES_SAMPLER` differ from upstream, see [Propagators](#propagators) and [Sampler](#sampler).
This page lists the variables that are needed most often.

## Installation directory

| Variable | Description |
| --- | --- |
| `OTEL_DOTNET_AUTO_HOME` | Absolute path to the extracted distribution directory. When it is not set, `instrument.sh` uses `$HOME/.otel-dotnet-auto`. We recommend setting it, before you source `instrument.sh`. |

## Dash0 environment variables

| Variable | Effect |
| --- | --- |
| `DASH0_OTEL_COLLECTOR_BASE_URL` | Sets the OTLP endpoint, unless `OTEL_EXPORTER_OTLP_ENDPOINT` is set. |
| `DASH0_DISABLE` | Set to `true` to turn the distribution off completely. |
| `DASH0_AUTOMATIC_SERVICE_NAME` | Set to `false` to stop the distribution from setting `service.version` from the application. |

`DASH0_BOOTSTRAP_SPAN`, `DASH0_FLUSH_ON_SIGTERM_SIGINT`, `DASH0_DEBUG` and `DASH0_DEBUG_PRINT_SPANS` from the other Dash0 distributions are not supported.

### `DASH0_OTEL_COLLECTOR_BASE_URL`

Set it to the base URL of your collector or of the Dash0 ingress, such as `http://localhost:4318`.
A trailing slash in the value is removed.

It is a default, so `OTEL_EXPORTER_OTLP_ENDPOINT` on the workload overrides it.
That lets you set one endpoint for a whole host and still send a single workload somewhere else.

### `DASH0_DISABLE`

Set `DASH0_DISABLE=true` to turn the distribution off before it loads anything, so the application runs without any instrumentation.
Only the value `true` counts, in any case.

`OTEL_SDK_DISABLED=true` is different: it stops the export of telemetry, but the instrumentation stays loaded.

### `DASH0_AUTOMATIC_SERVICE_NAME`

When no service name is set, the distribution sets `service.name` and `service.version` from the application's entry assembly.
[How the service name is chosen](resource-detection.md#how-the-service-name-is-chosen) describes the order, and what `DASH0_AUTOMATIC_SERVICE_NAME=false` turns off.

## Service identity and resource attributes

| Variable | Description |
| --- | --- |
| `OTEL_SERVICE_NAME` | Sets the `service.name` resource attribute. The Dash0 operator sets it from the workload metadata. |
| `OTEL_RESOURCE_ATTRIBUTES` | Additional resource attributes as comma-separated `key=value` pairs. |

The distribution also adds the attributes of the upstream resource detectors, for example for the process, the host, and the OpenTelemetry SDK, and the `telemetry.distro.name` and `telemetry.distro.version` attributes.
[Resource detection](resource-detection.md) lists them, with and without a configuration file.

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

## Sampler

| Variable | Description |
| --- | --- |
| `OTEL_TRACES_SAMPLER` | Sampler for traces: `always_on`, `always_off`, `traceidratio`, `parentbased_always_on`, `parentbased_always_off`, or `parentbased_traceidratio`. The default is `always_on`. Upstream's default is `parentbased_always_on`. |
| `OTEL_TRACES_SAMPLER_ARG` | Sampling probability for `traceidratio` and `parentbased_traceidratio`, a number from 0 to 1, such as `0.25`. |

With the default, the application records every span, also when the incoming `traceparent` header has the sampled flag off.
So a caller that samples, such as a load balancer, an API gateway or a client SDK that keeps 10% of traces, does not decide which spans this application records.
This can increase the number of spans for services behind such a caller.

To follow the caller's sampling decision instead, as upstream does:

```sh
export OTEL_TRACES_SAMPLER=parentbased_always_on
```

With a configuration file (`OTEL_CONFIG_FILE`), the sampler comes from `tracer_provider.sampler`, and `always_on` applies only when the file declares no sampler.
To follow the caller's sampling decision with a file, declare a `parent_based` sampler:

```yaml
tracer_provider:
  sampler:
    parent_based:
      root:
        always_on:
```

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
| `DASH0_DISABLE` | Set to `true` to turn the distribution off completely, see [Dash0 environment variables](#dash0-environment-variables). |
| `OTEL_DOTNET_AUTO_LOG_DIRECTORY` | Directory for the diagnostic logs of the distribution itself. |
| `OTEL_LOG_LEVEL` | Level of the diagnostic logs: `none`, `error`, `warn`, `info` (default), or `debug`. |

To remove the instrumentation completely, start the application without the variables that `instrument.sh` sets.

## Configuration file

Instead of environment variables, the instrumentation can be configured with an OpenTelemetry declarative configuration file in YAML.
The distribution picks the file as follows:

1. The file that `OTEL_CONFIG_FILE` names, when the variable is set and not empty.
   If that file does not exist, no telemetry is exported, and the error is written only to the instrumentation log.
2. Otherwise, `/etc/opentelemetry/dotnet/otel-config.yaml`, when it exists.
3. Otherwise, no file is used, and the environment variables configure the instrumentation.

`OTEL_EXPERIMENTAL_FILE_BASED_CONFIGURATION_ENABLED` overrides this choice when it is set: `true` always uses a file, and any other value, such as `false`, never does.

A file replaces most `OTEL_*` variables.
A few, such as `OTEL_DOTNET_AUTO_HOME` and the attribute limits, are still read from the environment.
The [file-based configuration reference](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/blob/dash0-main/docs/file-based-configuration.md) lists them and describes the file format.

`DASH0_DISABLE` applies with a file too.
`DASH0_OTEL_COLLECTOR_BASE_URL` applies only if the file refers to `${OTEL_EXPORTER_OTLP_ENDPOINT}`.
