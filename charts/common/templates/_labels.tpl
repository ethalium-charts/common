{{/*
Return the stable name and instance labels for workload and Service selectors.
Usage: include "common.labels.selector" .
*/}}
{{- define "common.labels.selector" -}}
app.kubernetes.io/name: {{ include "common.name" . | quote }}
app.kubernetes.io/instance: {{ include "common.fullname" . | quote }}
{{- end -}}

{{/*
Return the default labels for resource metadata.
Usage: include "common.labels.defaults" .
*/}}
{{- define "common.labels.defaults" -}}
{{ include "common.labels.selector" . }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
{{- with .Chart.AppVersion }}
    {{- $version := regexReplaceAll "[^A-Za-z0-9._-]" . "_" | trunc 63 | trimAll "._-" }}
    {{- with $version }}
app.kubernetes.io/version: {{ . | quote }}
    {{- end }}
{{- end }}
helm.sh/chart: {{ include "common.chart" . | quote }}
{{- end -}}

{{/*
Render and merge default, global, chart and optional resource labels in that order.
Usage: include "common.labels" .
       include "common.labels" (dict "context" $ "extra" .Values.podLabels)
*/}}
{{- define "common.labels" -}}
    {{- $context := default . .context -}}
    {{- $global := default dict $context.Values.global -}}
    {{- $defaults := include "common.labels.defaults" $context | fromYaml -}}
    {{- include "common.mixins.metadata.merge" (dict "context" $context "sources" (list $defaults $global.commonLabels $context.Values.commonLabels .extra)) -}}
{{- end -}}
