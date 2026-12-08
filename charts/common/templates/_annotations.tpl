{{/*
Return Helm release ownership annotations.
Usage: include "common.annotations.defaults" .
*/}}
{{- define "common.annotations.defaults" -}}
meta.helm.sh/release-name: {{ .Release.Name | quote }}
meta.helm.sh/release-namespace: {{ .Release.Namespace | quote }}
{{- end -}}

{{/*
Render and merge default, global, chart and optional resource annotations in order.
Usage: include "common.annotations" .
       include "common.annotations" (dict "context" $ "extra" .Values.podAnnotations)
*/}}
{{- define "common.annotations" -}}
    {{- $context := default . .context -}}
    {{- $global := default dict $context.Values.global -}}
    {{- $defaults := include "common.annotations.defaults" $context | fromYaml -}}
    {{- include "common.mixins.metadata.merge" (dict "context" $context "sources" (list $defaults $global.commonAnnotations $context.Values.commonAnnotations .extra)) -}}
{{- end -}}
