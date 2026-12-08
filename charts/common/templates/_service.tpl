{{/*
Return the fully qualified DNS name of a Service in the workload namespace.
Usage: include "common.service.dns" (list $ "my-service")
*/}}
{{- define "common.service.dns" -}}
    {{- $root := index . 0 -}}
    {{- $service := index . 1 -}}
    {{- printf "%s.%s.svc.%s" $service (include "common.namespace" $root) (include "common.clusterDomain" $root) -}}
{{- end -}}
