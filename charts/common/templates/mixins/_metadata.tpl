{{/*
Render each metadata source, then merge the resulting maps. Later sources win.
Maps support templates in keys and scalar values. YAML strings are rendered
before parsing. The returned values are strings, as required by Kubernetes.
Usage: include "common.mixins.metadata.merge" (dict "context" $ "sources" (list $global $local $resource))
*/}}
{{- define "common.mixins.metadata.merge" -}}
    {{- $result := dict -}}
    {{- range $index, $source := .sources -}}
        {{- if not (kindIs "invalid" $source) -}}
            {{- $path := printf "metadata source %d" (add $index 1) -}}
            {{- $entries := $source -}}
            {{- $renderEntries := kindIs "map" $source -}}
            {{- if kindIs "string" $source -}}
                {{- $yaml := include "common.mixins.tpl" (dict "value" $source "context" $.context) -}}
                {{- $entries = include "common.mixins.parse-map" (dict "yaml" $yaml "path" $path) | fromYaml -}}
            {{- else if not $renderEntries -}}
                {{- fail (printf "%s must be a map or a YAML string" $path) -}}
            {{- end -}}

            {{- $rendered := dict -}}
            {{- range $key, $value := $entries -}}
                {{- $text := "" -}}
                {{- if or (kindIs "map" $value) (kindIs "slice" $value) -}}
                    {{- fail (printf "%s key %q must have a scalar value" $path $key) -}}
                {{- else if not (kindIs "invalid" $value) -}}
                    {{- $text = toString $value -}}
                {{- end -}}
                {{- if $renderEntries -}}
                    {{- $key = include "common.mixins.tpl" (dict "value" $key "context" $.context) -}}
                    {{- $text = include "common.mixins.tpl" (dict "value" $text "context" $.context) -}}
                {{- end -}}
                {{- if not $key -}}
                    {{- fail (printf "%s rendered an empty key" $path) -}}
                {{- end -}}
                {{- if hasKey $rendered $key -}}
                    {{- fail (printf "%s rendered duplicate key %q" $path $key) -}}
                {{- end -}}
                {{- $_ := set $rendered $key $text -}}
            {{- end -}}
            {{- $result = mustMergeOverwrite $result $rendered -}}
        {{- end -}}
    {{- end -}}
    {{- with $result -}}
        {{- toYaml . -}}
    {{- end -}}
{{- end -}}
