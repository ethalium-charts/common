{{/*
Return the configured ServiceAccount name, the workload fullname when creating
an account, or "default" when using the namespace's default account.
Usage: include "common.serviceAccountName" .
*/}}
{{- define "common.serviceAccountName" -}}
    {{- $account := default dict .Values.serviceAccount -}}
    {{- $name := include "common.mixins.tpl" (dict "value" (default "" $account.name) "context" .) -}}
    {{- if $name -}}
        {{- $name -}}
    {{- else if $account.create -}}
        {{- include "common.fullname" . -}}
    {{- else -}}
        default
    {{- end -}}
{{- end -}}
