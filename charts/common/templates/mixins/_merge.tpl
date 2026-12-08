{{/*
Deep-merge maps or YAML map strings, giving earlier non-empty entries precedence.
Copies map inputs before merging so the caller's values remain untouched.
Usage: include "common.mixins.merge-map" (list $primary $fallback)
*/}}
{{- define "common.mixins.merge-map" -}}
    {{- $result := dict -}}
    {{- range $index, $source := . -}}
        {{- if kindIs "map" $source -}}
            {{- $result = mustMerge $result (deepCopy $source) -}}
        {{- else if kindIs "string" $source -}}
            {{- $path := printf "common.mixins.merge-map source %d" (add $index 1) -}}
            {{- $map := include "common.mixins.parse-map" (dict "yaml" $source "path" $path) | fromYaml -}}
            {{- $result = mustMerge $result $map -}}
        {{- end -}}
    {{- end -}}
    {{- with $result -}}
        {{- toYaml . -}}
    {{- end -}}
{{- end -}}

{{/*
Parse a YAML map. Nesting it under a wrapper key distinguishes Helm's parse
errors from maps that contain a legitimate key named Error.
*/}}
{{- define "common.mixins.parse-map" -}}
    {{- $yaml := regexReplaceAll "\\A[ \t\r\n]*---[ \t]*(#[^\r\n]*)?\r?\n" .yaml "" -}}
    {{- $yaml = regexReplaceAll "(?m)^[.][.][.][ \t]*(#[^\r\n]*)?[ \t\r\n]*\\z" $yaml "" -}}
    {{- $parsed := printf "value:%s" ($yaml | nindent 2) | fromYaml -}}
    {{- if hasKey $parsed "Error" -}}
        {{- fail (printf "%s contains invalid YAML: %s" .path $parsed.Error) -}}
    {{- end -}}
    {{- if kindIs "map" $parsed.value -}}
        {{- toYaml $parsed.value -}}
    {{- else if kindIs "invalid" $parsed.value -}}
        {{- "{}" -}}
    {{- else -}}
        {{- fail (printf "%s must render a YAML map" .path) -}}
    {{- end -}}
{{- end -}}
