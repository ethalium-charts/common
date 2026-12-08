{{/*
Return the chart name with the optional nameOverride.
Usage: include "common.name" .
*/}}
{{- define "common.name" -}}
    {{- include "common.mixins.create-name" (default .Chart.Name .Values.nameOverride) -}}
{{- end -}}

{{/*
Return fullnameOverride or the release name combined with the chart name.
Reuse the release name when it already contains the chart name.
Usage: include "common.fullname" .
*/}}
{{- define "common.fullname" -}}
    {{- if .Values.fullnameOverride -}}
        {{- include "common.mixins.create-name" .Values.fullnameOverride -}}
    {{- else -}}
        {{- $name := include "common.name" . -}}
        {{- if contains $name .Release.Name -}}
            {{- include "common.mixins.create-name" .Release.Name -}}
        {{- else -}}
            {{- include "common.mixins.create-name" (list .Release.Name $name) -}}
        {{- end -}}
    {{- end -}}
{{- end -}}

{{/*
Return the chart name and version as a Kubernetes label value.
Usage: include "common.chart" .
*/}}
{{- define "common.chart" -}}
    {{- printf "%s-%s" .Chart.Name (.Chart.Version | replace "+" "_") | trunc 63 | trimAll "._-" -}}
{{- end -}}

{{/*
Return namespaceOverride or the release namespace.
Usage: include "common.namespace" .
*/}}
{{- define "common.namespace" -}}
    {{- default .Release.Namespace .Values.namespaceOverride -}}
{{- end -}}

{{/*
Return the configured DNS cluster domain or cluster.local.
Usage: include "common.clusterDomain" .
*/}}
{{- define "common.clusterDomain" -}}
    {{- default "cluster.local" .Values.clusterDomain -}}
{{- end -}}
