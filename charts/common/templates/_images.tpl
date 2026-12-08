{{/*
Build an image reference from registry, repository and tag or digest.
global.imageRegistry overrides the image registry. A digest takes precedence
over a tag. Use the chart appVersion as the default tag when available.
Usage: include "common.images.image" (dict "image" .Values.image "context" $)
*/}}
{{- define "common.images.image" -}}
    {{- $image := default dict .image -}}
    {{- $global := default dict .context.Values.global -}}
    {{- $registry := default $image.registry $global.imageRegistry -}}
    {{- $repository := include "common.mixins.tpl" (dict "value" (default "" $image.repository) "context" .context) -}}
    {{- $reference := required "image.repository is required" $repository -}}
    {{- with $registry -}}
        {{- $registry = include "common.mixins.tpl" (dict "value" . "context" $.context) -}}
        {{- if $registry -}}
            {{- $reference = printf "%s/%s" (trimSuffix "/" $registry) (trimPrefix "/" $reference) -}}
        {{- end -}}
    {{- end -}}
    {{- $digest := include "common.mixins.tpl" (dict "value" (default "" $image.digest) "context" .context) -}}
    {{- if $digest -}}
        {{- printf "%s@%s" $reference $digest -}}
    {{- else -}}
        {{- $tag := include "common.mixins.tpl" (dict "value" (default .context.Chart.AppVersion $image.tag) "context" .context) -}}
        {{- if $tag -}}
            {{- $reference = printf "%s:%s" $reference $tag -}}
        {{- end -}}
        {{- $reference -}}
    {{- end -}}
{{- end -}}

{{/*
Return unique imagePullSecrets from global, chart and per-image lists.
Each list accepts secret names or objects with a name field.
Usage: include "common.images.pullSecrets" (dict "images" (list .Values.image) "context" $)
*/}}
{{- define "common.images.pullSecrets" -}}
    {{- $global := default dict .context.Values.global -}}
    {{- $lists := list $global.imagePullSecrets .context.Values.imagePullSecrets -}}
    {{- range .images -}}
        {{- with . -}}
            {{- $lists = append $lists .pullSecrets -}}
        {{- end -}}
    {{- end -}}
    {{- $seen := dict -}}
    {{- $secrets := list -}}
    {{- range $list := $lists -}}
        {{- range $entry := $list -}}
            {{- $name := $entry -}}
            {{- if kindIs "map" $entry -}}
                {{- $name = $entry.name -}}
            {{- end -}}
            {{- if not (kindIs "string" $name) -}}
                {{- fail "imagePullSecrets entries must be names or objects with a name field" -}}
            {{- end -}}
            {{- $name = include "common.mixins.tpl" (dict "value" $name "context" $.context) -}}
            {{- if and $name (not (hasKey $seen $name)) -}}
                {{- $_ := set $seen $name true -}}
                {{- $secrets = append $secrets (dict "name" $name) -}}
            {{- end -}}
        {{- end -}}
    {{- end -}}
    {{- with $secrets -}}
        {{- toYaml . -}}
    {{- end -}}
{{- end -}}
