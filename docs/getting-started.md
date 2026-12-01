# Getting started

## Download the archive

Download the archive for your platform from the [releases page](https://github.com/dash0hq/opentelemetry-dotnet-distribution/releases) and extract it.
This example uses the glibc x86_64 archive.
For another platform, change `ARCHIVE` to one of the names in the [overview](overview).

```bash
VERSION=1.1.3
ARCHIVE=dash0-opentelemetry-dotnet-instrumentation-linux-x64.tar.gz
export OTEL_DOTNET_AUTO_HOME=/opt/dash0/otel-dotnet-auto
mkdir -p "${OTEL_DOTNET_AUTO_HOME}"
curl -fsSL "https://github.com/dash0hq/opentelemetry-dotnet-distribution/releases/download/v${VERSION}/${ARCHIVE}" \
  | tar -xz -C "${OTEL_DOTNET_AUTO_HOME}"
```

The archive extracts to this layout:

```
net/                                    # managed assemblies for .NET 6.0 to 9.0
AdditionalDeps/                         # deps.json overrides for each .NET version
linux-<arch>/ or linux-musl-<arch>/     # the native profiler library
integrations.json
instrument.sh                           # sets the .NET runtime variables
LICENSE, NOTICE
```

## Attach it to your application

Point the instrumentation at an OpenTelemetry collector, source `instrument.sh`, and start the application from the same shell:

```bash
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
export OTEL_SERVICE_NAME=my-service
. "${OTEL_DOTNET_AUTO_HOME}/instrument.sh"
dotnet my-application.dll
```

`OTEL_DOTNET_AUTO_HOME` must be set, as an absolute path, before you source `instrument.sh`.
The script sets the variables that make the .NET runtime load the instrumentation: `CORECLR_ENABLE_PROFILING`, `CORECLR_PROFILER`, `CORECLR_PROFILER_PATH_64`, `DOTNET_STARTUP_HOOKS`, `DOTNET_ADDITIONAL_DEPS` and `DOTNET_SHARED_STORE`.
Every .NET process started from that shell is instrumented.

That is enough to instrument every supported library in the application and export traces, metrics and logs over OTLP/HTTP.
The application needs no OpenTelemetry code and no rebuild.

Every standard `OTEL_*` variable works as it does with the upstream automatic instrumentation.
One default differs; see [overview](overview#defaults-that-differ-from-upstream).

## Send directly to Dash0

To export directly to Dash0 instead of a local collector, use your organization's [OTLP endpoint](/docs/dash0/miscellaneous/glossary/endpoints) and an [auth token](/docs/dash0/miscellaneous/glossary/auth-tokens).

```bash
export OTEL_EXPORTER_OTLP_ENDPOINT=https://ingress.<region>.<cloud>.dash0.com
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer ${DASH0_AUTH_TOKEN},Dash0-Dataset=default"
. "${OTEL_DOTNET_AUTO_HOME}/instrument.sh"
dotnet my-application.dll
```

## Check that it is active

`telemetry.distro.name="dash0-dotnet"` on the resource of the exported telemetry means the distribution is in effect.

If nothing arrives, set `OTEL_DOTNET_AUTO_LOG_DIRECTORY` to a writable directory and look at the log files the instrumentation writes there.

## Turn it off

Set `OTEL_SDK_DISABLED=true` to stop all export while keeping the instrumentation loaded.
To stop it from loading at all, start the application from a shell that has not sourced `instrument.sh`.
