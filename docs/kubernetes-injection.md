# Kubernetes injection

The [Dash0 operator](https://github.com/dash0hq/dash0-operator) instruments .NET workloads with this distribution, without changes to the image.
Each operator release pins one version of the distribution, and its instrumentation image carries both the glibc and the musl archive for the node's architecture.

When the operator instruments a pod, it mounts the instrumentation image into the pod and adds the OpenTelemetry injector to the container.
When a .NET process starts, the injector picks the archive that matches the container's C library and sets the variables that `instrument.sh` would set.
It instruments processes running .NET 6 or later.
The operator also points `OTEL_EXPORTER_OTLP_ENDPOINT` at its collector and derives the service name from the workload's metadata.

You do not need to download an archive or source `instrument.sh` in a pod the operator instruments.
Do not add the distribution to the image yourself as well, because the process would then be configured twice.

To set any of the variables in [configuration](configuration), add them to the container's environment.
The operator does not overwrite `OTEL_EXPORTER_OTLP_ENDPOINT`, `OTEL_SERVICE_NAME` or `OTEL_RESOURCE_ATTRIBUTES` when the container already sets them.
