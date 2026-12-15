# Dash0 OpenTelemetry Distribution for .NET

An opinionated, zero-code [OpenTelemetry](https://opentelemetry.io) distribution
for .NET on Linux. It packages Dash0's fork of upstream
[`opentelemetry-dotnet-instrumentation`](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation)
(branch `dash0-main`) into ready-to-mount `x64` and `arm64` tracer-home
archives, published as GitHub Releases and consumable straight from
[Dash0](https://www.dash0.com).

## Intended use

This distribution is primarily intended to be injected into .NET workloads by
the [Dash0 Kubernetes operator](https://github.com/dash0hq/dash0-operator),
which instruments them without code changes. Each release attaches two
tarballs (one per Linux architecture) that extract to the upstream
`bin/tracer-home` layout and are wired in via the standard CoreCLR profiler
environment variables:

```sh
export OTEL_DOTNET_AUTO_HOME=/path/to/tracer-home
. "${OTEL_DOTNET_AUTO_HOME}/instrument.sh"
```

`instrument.sh` sets `CORECLR_ENABLE_PROFILING`, `CORECLR_PROFILER`,
`CORECLR_PROFILER_PATH_64`, `DOTNET_STARTUP_HOOKS`, and the
`DOTNET_ADDITIONAL_DEPS` / `DOTNET_SHARED_STORE` chain. Any .NET process
launched from that shell is instrumented. In a Kubernetes pod the Dash0
operator handles the mount and env-var injection.

Upstream sources are **not** vendored here. This repository's job is to
fetch upstream at a pinned commit, patch known-stale build steps at CI time,
build, and publish signed release tarballs.

## Requirements

- **Linux** on **x86_64** or **aarch64**. Pick the archive that matches the
  target container's libc:
  - **glibc ≥ 2.23** — the `linux-x64` and `linux-arm64` archives. Native
    code is built inside Ubuntu 16.04 (x64) and 18.04 (arm64) containers;
    CI checks that the arm64 library still needs only glibc 2.23.
  - **musl ≥ 1.2** — the `linux-musl-x64` and `linux-musl-arm64` archives.
    Built inside Alpine 3.20 (musl 1.2.5). Use these for Alpine-based
    .NET images.
- **.NET** runtime **6.0 – 10.0**. The upstream instrumentation supports .NET
  Framework as well, but this distribution ships Linux-only archives and
  does not include the Windows-only `netfx/` subtree.

## Installation

Download and extract a release archive. Replace `<tag>` with the target
release (e.g. `v0.1.0`) and pick the archive that matches the target
container's libc and architecture:

- `dash0-opentelemetry-dotnet-instrumentation-linux-x64.tar.gz`
- `dash0-opentelemetry-dotnet-instrumentation-linux-arm64.tar.gz`
- `dash0-opentelemetry-dotnet-instrumentation-linux-musl-x64.tar.gz`
- `dash0-opentelemetry-dotnet-instrumentation-linux-musl-arm64.tar.gz`

```sh
mkdir -p /opt/dash0/otel-dotnet-auto
curl -fsSL \
  https://github.com/dash0hq/opentelemetry-dotnet-distribution/releases/download/<tag>/<archive> \
  | tar -xz -C /opt/dash0/otel-dotnet-auto

export OTEL_DOTNET_AUTO_HOME=/opt/dash0/otel-dotnet-auto
. "${OTEL_DOTNET_AUTO_HOME}/instrument.sh"
```

Each archive extracts to:

```
net/                                    # net6.0 – net9.0 managed assemblies + StartupHook + Loader
AdditionalDeps/                         # deps.json overrides per .NET version
linux-<arch>/ or linux-musl-<arch>/     # OpenTelemetry.AutoInstrumentation.Native.so
integrations.json
instrument.sh                           # sets CoreCLR profiler env vars
LICENSE, NOTICE
```

Each release records the exact upstream commit SHA the archives were built
from.

## What it does

Sourcing `instrument.sh` turns on the .NET CoreCLR profiler API and points
the runtime at the OpenTelemetry auto-instrumentation. On process startup
the distribution:

- exports **traces, metrics, and logs** over OTLP (default: HTTP/protobuf)
  to whatever collector `OTEL_EXPORTER_OTLP_ENDPOINT` (or the Dash0
  operator's injected value) points at;
- attaches the CoreCLR profiler to the .NET process and enables all
  instrumentations upstream ships (ASP.NET Core, HttpClient, gRPC, EF Core,
  StackExchange.Redis, MongoDB, Kafka, RabbitMQ, and more — see the
  [upstream list](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation#supported-libraries-frameworks-and-runtimes));
- propagates trace context with `tracecontext,baggage,xray` unless
  `OTEL_PROPAGATORS` is set, so traces stay connected through AWS load
  balancers (see [Propagators](#propagators));
- records every span with the `always_on` sampler unless
  `OTEL_TRACES_SAMPLER` is set, also when the caller's `traceparent` is not
  sampled (see [Sampler](#sampler));
- adds resource attributes: upstream's defaults (process, host, SDK, plus
  any `OTEL_SERVICE_NAME` / `OTEL_RESOURCE_ATTRIBUTES`), and the
  distribution identity (`telemetry.distro.name = dash0-dotnet`,
  `telemetry.distro.version`).

## Configuration

Behavior is driven entirely by environment variables, following upstream's
[configuration reference](https://opentelemetry.io/docs/zero-code/dotnet/configuration/).
The most common ones:

| Variable | Description |
| --- | --- |
| `OTEL_DOTNET_AUTO_HOME` | Absolute path to the extracted tracer-home directory. When unset, `instrument.sh` uses `$HOME/.otel-dotnet-auto`. Recommended; set it before sourcing `instrument.sh`. |
| `OTEL_SERVICE_NAME` | Sets `service.name` for the workload. The Dash0 operator sets this from workload metadata. |
| `OTEL_RESOURCE_ATTRIBUTES` | Additional resource attributes as `key=value` pairs. |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | OTLP collector endpoint. The Dash0 operator points this at the in-cluster collector. |
| `OTEL_EXPORTER_OTLP_HEADERS` | Extra OTLP headers (e.g. an authorization token when exporting directly to Dash0 rather than through the operator's collector). |
| `OTEL_EXPORTER_OTLP_PROTOCOL` | `http/protobuf` (default) or `grpc`. |
| `OTEL_DOTNET_AUTO_TRACES_ENABLED_INSTRUMENTATIONS` | Comma-separated allowlist of trace instrumentations. If unset, all are enabled. |
| `OTEL_DOTNET_AUTO_METRICS_ENABLED_INSTRUMENTATIONS` | Same, for metrics. |
| `OTEL_DOTNET_AUTO_LOGS_ENABLED_INSTRUMENTATIONS` | Same, for logs. |
| `OTEL_DOTNET_AUTO_LOG_DIRECTORY` | Where the profiler writes its own diagnostic logs. |
| `OTEL_PROPAGATORS` | Comma-separated propagators: `tracecontext`, `baggage`, `b3multi`, `b3`, `xray`. Default: `tracecontext,baggage,xray`. |
| `OTEL_TRACES_SAMPLER` | Trace sampler. Default: `always_on`. Set `parentbased_always_on` to follow the caller's sampling decision. |
| `OTEL_SDK_DISABLED` | Set to `true` to disable telemetry export while keeping the profiler loaded. |
| `DASH0_DISABLE` | Set to `true` to turn the distribution off completely, before it loads anything. |

Any other `OTEL_*` variable that upstream honors works here too. The
propagator default differs from upstream's `tracecontext,baggage`, and the
sampler default from upstream's `parentbased_always_on`, as described below.

### Propagators

> [!WARNING]
> **Breaking change:** the default propagators change from
> `tracecontext,baggage` to `tracecontext,baggage,xray`. When a request carries
> both `traceparent` and `X-Amzn-Trace-Id`, the X-Ray context wins over
> `traceparent`. This can attach spans to the wrong parent when a hop in
> between forwards incoming headers unchanged but writes a new `traceparent`,
> such as a proxy instrumented with `tracecontext` only: the forwarded X-Ray
> header still points at the hop before that proxy. Set
> `OTEL_PROPAGATORS=tracecontext,baggage` to restore the old behavior.

The default `tracecontext,baggage,xray` writes both `traceparent` and the AWS
X-Ray `X-Amzn-Trace-Id` header on outgoing requests, and reads both on incoming
ones. When both headers are valid, the X-Ray context wins. An X-Ray header with
only a `Root` (what an AWS load balancer adds to a request that had no X-Ray
header) is ignored, and the `traceparent` context is kept.

X-Ray wins wherever `xray` sits in the list, so reordering `OTEL_PROPAGATORS`
(for example `xray,tracecontext,baggage`) doesn't change which context is
used. Leaving `xray` out is the only way to make `traceparent` win.

Setting `OTEL_PROPAGATORS` replaces the default entirely. With a configuration
file (`OTEL_CONFIG_FILE`), the propagators come from the file's `propagator`
section instead, and `OTEL_PROPAGATORS` applies only if the file references it,
as in `composite_list: ${OTEL_PROPAGATORS}`. The default is used only when the
file has no `propagator` section. See the fork's
[file-based configuration docs](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/blob/dash0-main/docs/file-based-configuration.md#propagator-configuration).

### Sampler

> [!WARNING]
> **Behavior change:** the default sampler changes from
> `parentbased_always_on` to `always_on`. Services behind a caller that samples,
> such as a load balancer, an API gateway or a client SDK that keeps 10% of
> traces, now record spans for every request, which can increase span volume.
> Set `OTEL_TRACES_SAMPLER=parentbased_always_on` to restore the old behavior.

With `always_on`, each process records its own spans, also when the incoming
`traceparent` has the sampled flag off. A sampler you set through
`OTEL_TRACES_SAMPLER` replaces the default.

With a configuration file (`OTEL_CONFIG_FILE`), the sampler comes from
`tracer_provider.sampler`, and `always_on` applies only when the file declares
no sampler. Declare a `parent_based` sampler there to follow the caller's
decision. See the fork's
[file-based configuration docs](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/blob/dash0-main/docs/file-based-configuration.md#sampler-configuration).

## Development

Release automation and the CI patches applied to upstream at build time are
documented in [RELEASE.md](RELEASE.md).

Historic PoC and spike work is preserved on two backup branches:

- `backup/main-pre-reset` — earlier iteration of the distribution scaffold,
  per-RID bundle assembler, and the U1 substitution-mechanism spike.
- `backup/add-clientserver-build-example` — an initial client-server app
  that drove the agent-binaries build.

Neither is on the release path.

## License

Distribution scaffolding in this repository (workflow, docs) is under the
same license as the upstream project. Published archives include the
upstream project's `LICENSE` and `NOTICE` files.
