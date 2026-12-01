# Overview

The Dash0 distribution of OpenTelemetry for .NET is a build of the [OpenTelemetry .NET automatic instrumentation](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation) for Linux.
It instruments a .NET application without code changes, the same way the upstream automatic instrumentation does, and adds the Dash0 resource attributes and defaults on top.

Download it from the [releases page](https://github.com/dash0hq/opentelemetry-dotnet-distribution/releases).
Each release has four archives, one for each combination of C library and CPU architecture:

| Archive | For |
|---|---|
| `dash0-opentelemetry-dotnet-instrumentation-linux-x64.tar.gz` | x86_64, glibc 2.23 or later |
| `dash0-opentelemetry-dotnet-instrumentation-linux-arm64.tar.gz` | aarch64, glibc 2.23 or later |
| `dash0-opentelemetry-dotnet-instrumentation-linux-musl-x64.tar.gz` | x86_64, musl 1.2 or later, such as Alpine |
| `dash0-opentelemetry-dotnet-instrumentation-linux-musl-arm64.tar.gz` | aarch64, musl 1.2 or later, such as Alpine |

Pick the archive that matches the container or host the application runs in, not the machine you build on.
[Getting started](getting-started) shows how to install one.

## Supported runtimes

.NET 6.0 to 9.0 on Linux.
The distribution does not include the .NET Framework support or the Windows files of the upstream project.

## What it adds to the upstream automatic instrumentation

Every span, metric and log record carries these resource attributes.

| Attribute | Value |
|---|---|
| `telemetry.distro.name` | `dash0-dotnet` |
| `telemetry.distro.version` | The version of this distribution |

Everything else comes from the upstream automatic instrumentation.
It instruments the same libraries, such as ASP.NET Core, `HttpClient`, gRPC, Entity Framework Core, `StackExchange.Redis`, MongoDB, Kafka and RabbitMQ.
The [upstream list](https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation#supported-libraries-frameworks-and-runtimes) has all of them.

## Defaults that differ from upstream

Read this before you replace the upstream automatic instrumentation with this distribution.
One standard default is changed:

| Variable | This distribution | Upstream |
|---|---|---|
| `OTEL_PROPAGATORS` | `tracecontext,baggage,xray` | `tracecontext,baggage` |

The propagator list adds an `X-Amzn-Trace-Id` header to every outgoing request.
It is only a default, so a value you set yourself wins.
[Configuration](configuration#otel_propagators) explains the choice and how to keep the upstream behavior.

## Kubernetes

The Dash0 operator instruments .NET workloads with this distribution.
[Kubernetes injection](kubernetes-injection) describes how.
