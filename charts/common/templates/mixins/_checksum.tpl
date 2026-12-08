{{/*
Hash a rendered template from the calling chart with SHA-256.
Return an empty string when the rendered template is empty or whitespace.
Usage: include "common.mixins.template.checksum" (list $ "/configmap.yaml")
*/}}
{{- define "common.mixins.template.checksum" -}}
    {{- $root := index . 0 -}}
    {{- $template := trimAll "/" (index . 1) -}}
    {{- with (include (printf "%s/%s" $root.Template.BasePath $template) $root | trim) -}}
        {{- sha256sum . -}}
    {{- end -}}
{{- end -}}

{{/*
Return a checksum annotation map with a checksum/<template> key.
Usage: include "common.mixins.template.checksum.map" (list $ "/configmap.yaml")
*/}}
{{- define "common.mixins.template.checksum.map" -}}
    {{- $template := trimAll "/" (index . 1) -}}
    {{- $result := dict -}}
    {{- with (include "common.mixins.template.checksum" .) -}}
        {{- $key := regexReplaceAll "[^A-Za-z0-9_-]" ($template | replace "/" "_" | replace "." "_") "_" | trimAll "_-" -}}
        {{- if or (not $key) (gt (len $key) 63) -}}
            {{- $key = printf "template-%s" (sha256sum $template | trunc 32) -}}
        {{- end -}}
        {{- $_ := set $result (printf "checksum/%s" $key) . -}}
    {{- end -}}
    {{- toYaml $result -}}
{{- end -}}
