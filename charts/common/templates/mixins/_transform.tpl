{{/*
Stably sort maps by the string representation of the selected scalar field.
Usage: include "common.mixins.transform.sortByKey" (list $items "name")
*/}}
{{- define "common.mixins.transform.sortByKey" -}}
    {{- $key := index . 1 -}}
    {{- $groups := dict -}}
    {{- range $index, $item := index . 0 -}}
        {{- if not (and (kindIs "map" $item) (hasKey $item $key)) -}}
            {{- fail (printf "common.mixins.transform.sortByKey: item %d must be a map with key %q" $index $key) -}}
        {{- end -}}
        {{- $value := index $item $key -}}
        {{- if or (kindIs "invalid" $value) (kindIs "map" $value) (kindIs "slice" $value) -}}
            {{- fail (printf "common.mixins.transform.sortByKey: item %d key %q must be a non-null scalar" $index $key) -}}
        {{- end -}}
        {{- $selector := toString $value -}}
        {{- $_ := set $groups $selector (append (default (list) (get $groups $selector)) $item) -}}
    {{- end -}}
    {{- $result := list -}}
    {{- range keys $groups | sortAlpha -}}
        {{- $result = concat $result (get $groups .) -}}
    {{- end -}}
    {{- toYaml $result -}}
{{- end -}}
