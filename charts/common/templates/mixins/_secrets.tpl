{{/*
Select an existing Secret when contextRef.name and contextRef.keys[key] are set.
Fallbacks are secretName and key. contextRef and its keys map are optional.
Usage: include "common.mixins.secretRef.name" (dict "secretName" $name "contextRef" .Values.auth.existingSecret "key" "password")
       include "common.mixins.secretRef.key" (dict "contextRef" .Values.auth.existingSecret "key" "password")
*/}}
{{- define "common.mixins.secretRef.name" -}}
    {{- $ref := default dict .contextRef -}}
    {{- if and $ref.name (get (default dict $ref.keys) .key) -}}
        {{- $ref.name -}}
    {{- else -}}
        {{- .secretName -}}
    {{- end -}}
{{- end -}}

{{- define "common.mixins.secretRef.key" -}}
    {{- $ref := default dict .contextRef -}}
    {{- $key := get (default dict $ref.keys) .key -}}
    {{- if and $ref.name $key -}}
        {{- $key -}}
    {{- else -}}
        {{- .key -}}
    {{- end -}}
{{- end -}}

{{/*
Return a name/key map suitable for valueFrom.secretKeyRef.
Usage: include "common.mixins.secretRef" (dict "secretName" $name "contextRef" .Values.auth.existingSecret "key" "password")
*/}}
{{- define "common.mixins.secretRef" -}}
    {{- $name := include "common.mixins.secretRef.name" . -}}
    {{- $key := include "common.mixins.secretRef.key" . -}}
    {{- dict "name" $name "key" $key | toYaml -}}
{{- end -}}
