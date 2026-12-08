{{/*
Join name parts with hyphens and truncate to the 63-character DNS label limit.
Usage: include "common.mixins.create-name" "my-app"
       include "common.mixins.create-name" (list "my-app" "worker")
*/}}
{{- define "common.mixins.create-name" -}}
    {{- if kindIs "slice" . -}}
        {{- join "-" . | trunc 63 | trimAll "-" -}}
    {{- else if kindIs "string" . -}}
        {{- trunc 63 . | trimAll "-" -}}
    {{- end -}}
{{- end -}}
