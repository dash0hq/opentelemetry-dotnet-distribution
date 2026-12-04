# Changelog

Changes in the Dash0 distribution of OpenTelemetry .NET auto-instrumentation:
this repo's own, and those of
[dash0hq/opentelemetry-dotnet-instrumentation](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation),
Dash0's fork of upstream (links marked `instrumentation#`). Upstream changes are
in [its changelog](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/blob/main/CHANGELOG.md);
each release names the upstream commit it is based on.

This file is generated from `.chloggen/` entries at release time; see
[.chloggen/README.md](.chloggen/README.md). Don't edit it by hand.

<!-- next version -->

## 1.1.3 - 2026-11-27

Upstream base: [`v1.16.0`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/releases/tag/v1.16.0) plus 121 commits ([`a98e7315`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/commit/a98e73155fa0d345a86fd45450edc1e4dbd1ab19)).

### New components

- `resource`: Add the `dash0_service_name` resource detector, which names a service with no usable `service.name` from `OTEL_SERVICE_NAME`, or else from the entry assembly name and version. ([instrumentation#23](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/23))

### Enhancements

- `exporter`: `DASH0_OTEL_COLLECTOR_BASE_URL` sets the OTLP endpoint when `OTEL_EXPORTER_OTLP_ENDPOINT` is unset or empty. ([instrumentation#24](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/24))

## 1.1.2 - 2026-11-25

Upstream base: [`v1.16.0`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/releases/tag/v1.16.0) plus 121 commits ([`a98e7315`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/commit/a98e73155fa0d345a86fd45450edc1e4dbd1ab19)).

### Enhancements

- `config`: Load `/etc/opentelemetry/dotnet/otel-config.yaml` by default when `OTEL_CONFIG_FILE` is not set. ([instrumentation#20](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/20))

## 1.1.1 - 2026-11-25

Upstream base: [`v1.16.0`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/releases/tag/v1.16.0) plus 121 commits ([`a98e7315`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/commit/a98e73155fa0d345a86fd45450edc1e4dbd1ab19)).

### Breaking changes

- `propagators`: Default propagators are `tracecontext,baggage,xray`, and X-Ray context wins over `traceparent` when both are present. ([instrumentation#17](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/17))

  Set `OTEL_PROPAGATORS=tracecontext,baggage` for upstream's default.

### New components

- `propagators`: Add the `xray` propagator, from `OpenTelemetry.Extensions.AWS`. ([instrumentation#17](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/17))

### Enhancements

- `config`: File-based configuration accepts the spec's list form for resource detectors, as well as a map. ([instrumentation#18](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/18))

### Bug fixes

- `resource`: User resource attributes win over detectors (backport of the upstream fix). ([instrumentation#19](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/19))

## 1.1.0 - 2026-11-19

Upstream base: [`v1.16.0`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/releases/tag/v1.16.0) plus 121 commits ([`a98e7315`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/commit/a98e73155fa0d345a86fd45450edc1e4dbd1ab19)).

### Enhancements

- `config`: `OTEL_CONFIG_FILE` alone enables file-based configuration. ([instrumentation#10](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/10))
- `config`: File-based configuration turns on all instrumentations unless the file opts in to specific ones, per signal. ([instrumentation#7](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/7))
- `config`: File-based configuration accepts the spec's list form for propagators (`- tracecontext:`). ([instrumentation#4](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/4))
- `distro`: `DASH0_DISABLE=true` turns the agent off before it loads anything. ([instrumentation#9](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/9))
- `distro`: `telemetry.distro.name` is `dash0-dotnet` and `telemetry.distro.version` is the release version. ([instrumentation#6](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/6))
- `resource`: Add resource attributes from `dash0-resource-attributes.txt` in `OTEL_DOTNET_AUTO_HOME`, if the file exists. ([instrumentation#11](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/11))

## 1.0.1 - 2026-10-20

Upstream base: [`v1.16.0`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/releases/tag/v1.16.0) plus 121 commits ([`a98e7315`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/commit/a98e73155fa0d345a86fd45450edc1e4dbd1ab19)).

### Bug fixes

- `runtime`: ASP.NET Core server spans are reported again on .NET 6. ([instrumentation#2](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation/issues/2))

## 1.0.0 - 2026-10-08

Upstream base: [`v1.16.0`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/releases/tag/v1.16.0) plus 121 commits ([`a98e7315`](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation/commit/a98e73155fa0d345a86fd45450edc1e4dbd1ab19)).

First release.

- Tracer-home archives for Linux x64 and arm64, glibc 2.23 or later and musl.
- Supports .NET 6 and .NET 7 on top of upstream's .NET 8 and later. ASP.NET Core
  instrumentation stays on 1.9.0 for them, the last version with a real
  net6.0/net7.0 build.
