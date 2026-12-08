{{/*
Deep-merge maps or YAML map strings, giving earlier non-empty entries precedence.
Copies map inputs before merging so the caller's values remain untouched.
Usage: include "common.mixins.merge" (list $primary $fallback)
*/}}
{{- define "common.mixins.merge" -}}
    {{- $result := dict -}}
    {{- range $index, $source := . -}}
        {{- if kindIs "map" $source -}}
            {{- $result = mustMerge $result (deepCopy $source) -}}
        {{- else if kindIs "string" $source -}}
            {{- $path := printf "common.mixins.merge source %d" (add $index 1) -}}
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

{{/* Compatibility alias for common.mixins.merge. */}}
{{- define "common.mixins.merge-map" -}}
    {{- include "common.mixins.merge" . -}}
{{- end -}}

{{/*
Merge items or lists of items by a string field. The last item for a key wins
and keeps the position of its first occurrence.
Usage: include "common.mixins.merge-by-key" (dict "key" "name" "items" (list $defaults $overrides))
*/}}
{{- define "common.mixins.merge-by-key" -}}
    {{- $key := required "common.mixins.merge-by-key requires a key" .key -}}
    {{- $collection := list -}}
    {{- range .items -}}
        {{- if kindIs "slice" . -}}
            {{- $collection = concat $collection . -}}
        {{- else if not (kindIs "invalid" .) -}}
            {{- $collection = append $collection . -}}
        {{- end -}}
    {{- end -}}
    {{- $items := dict -}}
    {{- $order := list -}}
    {{- range $index, $item := $collection -}}
        {{- if not (and (kindIs "map" $item) (hasKey $item $key)) -}}
            {{- fail (printf "common.mixins.merge-by-key: item %d must be a map with key %q" $index $key) -}}
        {{- end -}}
        {{- $id := index $item $key -}}
        {{- if not (kindIs "string" $id) -}}
            {{- fail (printf "common.mixins.merge-by-key: item %d key %q must be a string" $index $key) -}}
        {{- end -}}
        {{- if not (hasKey $items $id) -}}
            {{- $order = append $order $id -}}
        {{- end -}}
        {{- $_ := set $items $id $item -}}
    {{- end -}}
    {{- $result := list -}}
    {{- range $order -}}
        {{- $result = append $result (index $items .) -}}
    {{- end -}}
    {{- toYaml $result -}}
{{- end -}}
