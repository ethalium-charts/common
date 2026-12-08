{{/*
Return "true" when the OpenShift security API is available, otherwise an empty string.
Usage: if (include "common.compatibility.isOpenShift" .)
*/}}
{{- define "common.compatibility.isOpenShift" -}}
    {{- if .Capabilities.APIVersions.Has "security.openshift.io/v1" -}}
        true
    {{- end -}}
{{- end -}}
