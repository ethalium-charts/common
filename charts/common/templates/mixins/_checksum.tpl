{{/*
Return the SHA-256 checksum of a rendered template in the calling chart.
Usage: include "common.mixins.template.checksum" (list $ "/configmap.yaml")
*/}}
{{- define "common.mixins.template.checksum" -}}
    {{- $root := index . 0 -}}
    {{- $template := trimPrefix "/" (index . 1) -}}
    {{- include (printf "%s/%s" $root.Template.BasePath $template) $root | sha256sum -}}
{{- end -}}

{{/*
Return a checksum annotation map for a rendered template in the calling chart.
Usage: include "common.mixins.template.checksum.map" (list $ "/configmap.yaml")
*/}}
{{- define "common.mixins.template.checksum.map" -}}
    {{- $template := printf "/%s" (trimPrefix "/" (index . 1)) -}}
    {{- $key := printf "checksum%s" ($template | replace "/" "_" | replace "." "-") -}}
    {{- $key = regexReplaceAll "[^A-Za-z0-9_-]" $key "_" | trimAll "_-" -}}
    {{- if gt (len $key) 63 -}}
        {{- $key = printf "%s-%s" (trunc 50 $key) (sha256sum $template | trunc 12) -}}
    {{- end -}}
    {{- dict (printf "helm.sh/%s" $key) (include "common.mixins.template.checksum" .) | toYaml -}}
{{- end -}}
