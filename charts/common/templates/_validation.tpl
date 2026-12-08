{{/*
Check the kind of a supplied value. Missing values are allowed.
Usage: include "common.validate.type" (list "map" $value)
       include "common.validate.type.map" $value
*/}}
{{- define "common.validate.type" -}}
    {{- $expected := index . 0 -}}
    {{- $value := index . 1 -}}
    {{- if and (not (kindIs "invalid" $value)) (not (kindIs $expected $value)) -}}
        {{- fail (printf "invalid value: expected %s, got %s" $expected (kindOf $value)) -}}
    {{- end -}}
{{- end -}}

{{- define "common.validate.type.map" -}}
    {{- include "common.validate.type" (list "map" .) -}}
{{- end -}}

{{- define "common.validate.type.slice" -}}
    {{- include "common.validate.type" (list "slice" .) -}}
{{- end -}}

{{- define "common.validate.type.string" -}}
    {{- include "common.validate.type" (list "string" .) -}}
{{- end -}}

{{- define "common.validate.type.int" -}}
    {{- include "common.validate.type" (list "int" .) -}}
{{- end -}}

{{- define "common.validate.type.int64" -}}
    {{- include "common.validate.type" (list "int64" .) -}}
{{- end -}}

{{- define "common.validate.type.float64" -}}
    {{- include "common.validate.type" (list "float64" .) -}}
{{- end -}}

{{- define "common.validate.type.bool" -}}
    {{- include "common.validate.type" (list "bool" .) -}}
{{- end -}}

{{/*
Require a non-empty value. Use type validation for optional values.
Usage: include "common.validate.required" .Values.image
*/}}
{{- define "common.validate.required" -}}
    {{- if empty . -}}
        {{- fail "missing required value" -}}
    {{- end -}}
{{- end -}}
