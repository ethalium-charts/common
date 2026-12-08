{{/*
Return the Kubernetes version. Precedence is global override, chart override, then Helm capability.
Usage: include "common.capabilities.kubeVersion" .
*/}}
{{- define "common.capabilities.kubeVersion" -}}
    {{- $global := default dict .Values.global -}}
    {{- default (default .Capabilities.KubeVersion.Version .Values.kubeVersion) $global.kubeVersion -}}
{{- end -}}

{{/*
Return the stable Ingress API from Kubernetes 1.19 onward.
Charts targeting older versions must also provide the legacy Ingress spec.
*/}}
{{- define "common.capabilities.ingress.apiVersion" -}}
    {{- if semverCompare ">=1.19-0" (include "common.capabilities.kubeVersion" .) -}}
        networking.k8s.io/v1
    {{- else -}}
        networking.k8s.io/v1beta1
    {{- end -}}
{{- end -}}

{{/* Return the stable HorizontalPodAutoscaler API from Kubernetes 1.23 onward. */}}
{{- define "common.capabilities.hpa.apiVersion" -}}
    {{- if semverCompare ">=1.23-0" (include "common.capabilities.kubeVersion" .) -}}
        autoscaling/v2
    {{- else -}}
        autoscaling/v2beta2
    {{- end -}}
{{- end -}}

{{/* Return the stable PodDisruptionBudget API from Kubernetes 1.21 onward. */}}
{{- define "common.capabilities.pdb.apiVersion" -}}
    {{- if semverCompare ">=1.21-0" (include "common.capabilities.kubeVersion" .) -}}
        policy/v1
    {{- else -}}
        policy/v1beta1
    {{- end -}}
{{- end -}}
