{{/*
Flatten nested maps into dot-separated keys and encode lists as JSON strings.
Usage: include "common.mixins.dotify" $map
*/}}
{{- define "common.mixins.dotify" -}}
    {{- $out := dict -}}
    {{- include "common.mixins.__dotify" (dict "map" . "prefix" "" "out" $out) -}}
    {{- toYaml $out -}}
{{- end -}}

{{/* Walk the input map and accumulate its leaves in out. */}}
{{- define "common.mixins.__dotify" -}}
    {{- range $key, $value := .map -}}
        {{- $fullKey := $key -}}
        {{- if $.prefix -}}
            {{- $fullKey = printf "%s.%s" $.prefix $key -}}
        {{- end -}}
        {{- if kindIs "map" $value -}}
            {{- include "common.mixins.__dotify" (dict "map" $value "prefix" $fullKey "out" $.out) -}}
        {{- else -}}
            {{- if kindIs "slice" $value -}}
                {{- $value = mustToJson $value -}}
            {{- end -}}
            {{- $_ := set $.out $fullKey $value -}}
        {{- end -}}
    {{- end -}}
{{- end -}}
