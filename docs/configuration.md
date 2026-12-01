# Configuration

The distribution is configured with environment variables.
Every `OTEL_*` variable works as it does with the upstream automatic instrumentation, which [upstream's configuration reference](https://opentelemetry.io/docs/zero-code/dotnet/configuration/) documents.

## Common variables

| Variable | Description |
|---|---|
| `OTEL_DOTNET_AUTO_HOME` | Required. The absolute path of the extracted archive. Set it before you source `instrument.sh`. |
| `OTEL_SERVICE_NAME` | Sets `service.name`. The Dash0 operator sets it from the workload's metadata. |
| `OTEL_RESOURCE_ATTRIBUTES` | Additional resource attributes, as comma-separated `key=value` pairs. |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | The OTLP endpoint. The Dash0 operator points it at the collector in the cluster. |
| `OTEL_EXPORTER_OTLP_HEADERS` | Extra OTLP headers, such as an authorization header when you export directly to Dash0. |
| `OTEL_EXPORTER_OTLP_PROTOCOL` | `http/protobuf`, the default, or `grpc`. |
| `OTEL_DOTNET_AUTO_TRACES_ENABLED_INSTRUMENTATIONS` | A comma-separated list of the trace instrumentations to enable. When unset, all of them are enabled. |
| `OTEL_DOTNET_AUTO_METRICS_ENABLED_INSTRUMENTATIONS` | The same, for metrics. |
| `OTEL_DOTNET_AUTO_LOGS_ENABLED_INSTRUMENTATIONS` | The same, for logs. |
| `OTEL_DOTNET_AUTO_LOG_DIRECTORY` | The directory the instrumentation writes its own diagnostic logs to. |
| `OTEL_PROPAGATORS` | A comma-separated list of propagators: `tracecontext`, `baggage`, `b3multi`, `b3` and `xray`. |
| `OTEL_SDK_DISABLED` | Set to `true` to stop all export while keeping the instrumentation loaded. |

## Changed defaults

| Variable | This distribution | Upstream |
|---|---|---|
| `OTEL_PROPAGATORS` | `tracecontext,baggage,xray` | `tracecontext,baggage` |

### `OTEL_PROPAGATORS`

Outgoing requests carry an AWS `X-Amzn-Trace-Id` header as well as the W3C `traceparent` header.
This keeps one trace across an AWS Application Load Balancer, which reads and writes `X-Amzn-Trace-Id`.

When an incoming request carries both valid headers, the `X-Amzn-Trace-Id` context wins.
That can attach your span to the wrong parent when a proxy in front of you writes a new `traceparent` but forwards an older `X-Amzn-Trace-Id` unchanged.
If you see spans parented to the wrong service, go back to `traceparent` alone:

```bash
export OTEL_PROPAGATORS=tracecontext,baggage
```

An `X-Amzn-Trace-Id` header with only a `Root` field is ignored, and the `traceparent` context is kept.
That is the header an AWS load balancer adds to a request that arrived without one.

The X-Ray context wins wherever `xray` is in the list, so reordering the list, as in `xray,tracecontext,baggage`, does not change which context is used.
Leaving `xray` out is the only way to make `traceparent` win.

Setting `OTEL_PROPAGATORS` replaces the default entirely.

## Configuration files

When `OTEL_CONFIG_FILE` names a configuration file, the propagators come from the file's `propagator` section instead.
`OTEL_PROPAGATORS` then applies only if the file refers to it, as in `composite_list: ${OTEL_PROPAGATORS}`.
The `tracecontext,baggage,xray` default is used only when the file has no `propagator` section.
