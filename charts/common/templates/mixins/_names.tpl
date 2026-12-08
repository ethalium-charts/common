{{/*
Join name parts with hyphens and truncate to the 63-character DNS label limit.
Usage: include "common.mixins.names.create" (list "my-app" "worker")
*/}}
{{- define "common.mixins.names.create" -}}
    {{- if kindIs "slice" . -}}
        {{- join "-" . | trunc 63 | trimAll "-" -}}
    {{- else if kindIs "string" . -}}
        {{- trunc 63 . | trimAll "-" -}}
    {{- end -}}
{{- end -}}

{{/* Compatibility alias for common.mixins.names.create. */}}
{{- define "common.mixins.create-name" -}}
    {{- include "common.mixins.names.create" . -}}
{{- end -}}
