{{/*
Render a string or YAML-serialized value with the caller's Helm root.
Usage: include "common.mixins.tpl" (dict "value" .Values.extraEnv "context" $)
*/}}
{{- define "common.mixins.tpl" -}}
    {{- $text := .value -}}
    {{- if not (kindIs "string" $text) -}}
        {{- $text = toYaml $text -}}
    {{- end -}}
    {{- if contains "{{" $text -}}
        {{- tpl $text .context -}}
    {{- else -}}
        {{- $text -}}
    {{- end -}}
{{- end -}}
