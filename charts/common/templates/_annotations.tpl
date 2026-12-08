{{/*
Render and merge global, chart and optional resource annotations in that order.
Usage: include "common.annotations" .
       include "common.annotations" (dict "context" $ "extra" .Values.podAnnotations)
*/}}
{{- define "common.annotations" -}}
    {{- $context := default . .context -}}
    {{- $global := default dict $context.Values.global -}}
    {{- include "common.mixins.metadata.merge" (dict "context" $context "sources" (list $global.commonAnnotations $context.Values.commonAnnotations .extra)) -}}
{{- end -}}
