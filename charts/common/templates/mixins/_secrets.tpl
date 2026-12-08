{{/*
Return "true" when a managed Secret is needed. context.name and context.keys
describe an existing Secret. keys lists the logical keys to check and defaults
to the configured mapping keys, or the supplied values keys if none are mapped.
A key with an empty value in values is optional. Omitted values remain required.
Usage: include "common.mixins.secret.create" (dict "context" $existing "keys" (list "password") "values" $values)
*/}}
{{- define "common.mixins.secret.create" -}}
    {{- $ref := default dict .context -}}
    {{- $name := trim (default "" $ref.name) -}}
    {{- $mapped := default dict $ref.keys -}}
    {{- $values := default dict .values -}}
    {{- $keys := default (keys $mapped) .keys -}}
    {{- $keys = default (keys $values) $keys -}}
    {{- $create := and (not $name) (not $keys) -}}
    {{- range $key := $keys -}}
        {{- $hasExisting := and $name (get $mapped $key) -}}
        {{- $needsValue := or (not (hasKey $values $key)) (not (empty (get $values $key))) -}}
        {{- if and (not $hasExisting) $needsValue -}}
            {{- $create = true -}}
        {{- end -}}
    {{- end -}}
    {{- if $create -}}
        true
    {{- end -}}
{{- end -}}

{{/*
Return the existing Secret name if context maps the requested key.
Otherwise use secretName.
Usage: include "common.mixins.secret.name" (dict "context" $existing "key" "password" "secretName" $managed)
*/}}
{{- define "common.mixins.secret.name" -}}
    {{- $ref := default dict .context -}}
    {{- $name := trim (default "" $ref.name) -}}
    {{- $mappings := default dict $ref.keys -}}
    {{- if and $name .key (get $mappings .key) -}}
        {{- $name -}}
    {{- else -}}
        {{- .secretName -}}
    {{- end -}}
{{- end -}}

{{/*
Return the existing Secret key if context has a name and maps the requested key.
Otherwise use secretKey, which defaults to the logical key when omitted.
Usage: include "common.mixins.secret.key" (dict "context" $existing "key" "password" "secretKey" "generated-password")
*/}}
{{- define "common.mixins.secret.key" -}}
    {{- $ref := default dict .context -}}
    {{- $name := trim (default "" $ref.name) -}}
    {{- $mappings := default dict $ref.keys -}}
    {{- if and $name .key (get $mappings .key) -}}
        {{- get $mappings .key -}}
    {{- else if hasKey . "secretKey" -}}
        {{- .secretKey -}}
    {{- else -}}
        {{- .key -}}
    {{- end -}}
{{- end -}}

{{/*
Return a name/key map for valueFrom.secretKeyRef. Pass the existing Secret as
contextRef, and optionally pass a distinct secretKey for the managed Secret.
Usage: include "common.mixins.secretRef" (dict "secretName" $managed "contextRef" $existing "key" "password")
*/}}
{{- define "common.mixins.secretRef" -}}
    {{- $name := include "common.mixins.secretRef.name" . -}}
    {{- $key := include "common.mixins.secretRef.key" . -}}
    {{- dict "name" $name "key" $key | toYaml -}}
{{- end -}}

{{/* Resolve a Secret name using the contextRef parameter. */}}
{{- define "common.mixins.secretRef.name" -}}
    {{- include "common.mixins.secret.name" (dict "context" .contextRef "key" .key "secretName" .secretName) -}}
{{- end -}}

{{/* Resolve a Secret key using the contextRef parameter. */}}
{{- define "common.mixins.secretRef.key" -}}
    {{- $args := dict "context" .contextRef "key" .key -}}
    {{- if hasKey . "secretKey" -}}
        {{- $_ := set $args "secretKey" .secretKey -}}
    {{- end -}}
    {{- include "common.mixins.secret.key" $args -}}
{{- end -}}
