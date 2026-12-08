# Ethalium Common Library Chart

Shared [Helm library chart](https://helm.sh/docs/topics/library_charts/) helpers for Ethalium charts. Requires Helm 3.8 or later. Consumer charts target Kubernetes 1.23 or later.

## Installation

Add the dependency to your consumer chart's `Chart.yaml`.

```yaml
dependencies:
  - name: common
    version: 1.0.0
    repository: http://charts.ethalium.eu
```

For a local checkout, set `repository` to a `file://` URL relative to the consumer chart. For example, use `file://../common/charts/common` if the consumer chart is beside the `common` repository checkout.

Run these commands from the consumer chart directory to resolve the dependency and preview the manifests.

```bash
helm dependency update
helm template demo .
```

## Labels and annotations

Each source is rendered with the consumer chart's root context before it is merged. A source may be a map with templates in keys and scalar values or a YAML string containing template expressions. Values are emitted as strings, including numbers, booleans and empty strings.

| Priority | Labels | Annotations |
| --- | --- | --- |
| 1 (lowest) | `common.labels.defaults` | `common.annotations.defaults` |
| 2 | `global.commonLabels` | `global.commonAnnotations` |
| 3 | `commonLabels` | `commonAnnotations` |
| 4 (highest) | Resource labels passed as `extra` | Resource annotations passed as `extra` |

The highest-priority source wins when two keys become identical after rendering. This includes an explicit empty string. The default annotations record the Helm release name and namespace.

### Example values.yaml

```yaml
global:
  commonLabels:
    '{{ printf "%s/tier" "example.com" }}': shared
  commonAnnotations:
    example.com/team: platform
commonLabels:
  example.com/tier: application
commonAnnotations: |
  example.com/release: {{ .Release.Name | quote }}
podLabels:
  example.com/component: '{{ .Chart.Name }}'
podAnnotations:
  example.com/team: applications
```

With `helm template demo .`, the chart labels contain `example.com/tier: application` because both sources render to the same key. Annotations contain `example.com/release: demo`. A Pod that passes `podAnnotations` as `extra` gets `example.com/team: applications`.

### Example ConfigMap

Save this as `templates/configmap.yaml` in the consumer chart.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "common.fullname" . }}
  namespace: {{ include "common.namespace" . }}
  labels:
    {{- include "common.labels" . | nindent 4 }}
  {{- with (include "common.annotations" .) }}
  annotations:
    {{- . | nindent 4 }}
  {{- end }}
data:
  LOG_LEVEL: {{ .Values.logLevel | default "info" | quote }}
```

## Deployment example

Add the following to the example `values.yaml`. Replace the example image repository with your own. The example uses the namespace's default ServiceAccount. To use an existing account, set `serviceAccount.name`. If your chart creates an account, set `serviceAccount.create: true` and use the same name helper in the ServiceAccount manifest.

```yaml
image:
  registry: registry.example.com
  repository: apps/demo
  tag: "1.2.3"
serviceAccount:
  create: false
```

Save the Deployment as `templates/deployment.yaml`. Pass `$` as `context` when calling a helper from inside a `with` or `range`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "common.fullname" . }}
  namespace: {{ include "common.namespace" . }}
  labels:
    {{- include "common.labels" . | nindent 4 }}
spec:
  selector:
    matchLabels:
      {{- include "common.labels.selector" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "common.labels" (dict "context" $ "extra" .Values.podLabels) | nindent 8 }}
      {{- with (include "common.annotations" (dict "context" $ "extra" .Values.podAnnotations)) }}
      annotations:
        {{- . | nindent 8 }}
      {{- end }}
    spec:
      serviceAccountName: {{ include "common.serviceAccountName" . | quote }}
      {{- with (include "common.images.pullSecrets" (dict "images" (list .Values.image) "context" $)) }}
      imagePullSecrets:
        {{- . | nindent 8 }}
      {{- end }}
      containers:
        - name: app
          image: {{ include "common.images.image" (dict "image" .Values.image "context" $) | quote }}
```

Keep `app.kubernetes.io/name` and `app.kubernetes.io/instance` consistent between workload selectors and Pod labels when using `common.labels.selector`. The instance label uses `common.fullname`. Deployment selectors are immutable after creation.

### Roll out Pods when a ConfigMap changes

Replace the conditional annotations block in the Deployment's `spec.template.metadata` with this block. A change to the rendered `templates/configmap.yaml` updates the checksum in the Pod template and triggers a rollout.

```yaml
      annotations:
        checksum/config: {{ include "common.mixins.template.checksum" (list $ "/configmap.yaml") | quote }}
        {{- with (include "common.annotations" (dict "context" $ "extra" .Values.podAnnotations)) }}
        {{- . | nindent 8 }}
        {{- end }}
```

### Reference an existing Secret

The helper chooses the existing Secret when the name and the mapping for the requested key are present. Otherwise, it uses the generated name and the original key.

```yaml
# values.yaml
auth:
  existingSecret:
    name: app-credentials
    keys:
      password: db-password
```

Add this `env` block to the example container. Rendered with the example values, `DB_PASSWORD` reads `db-password` from `app-credentials`.

```yaml
          env:
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  {{- $auth := default dict .Values.auth }}
                  {{- $name := printf "%s-auth" (include "common.fullname" .) }}
                  {{- include "common.mixins.secretRef" (dict "secretName" $name "contextRef" $auth.existingSecret "key" "password") | nindent 18 }}
```

## Service DNS, list merging and validation

Use the Service DNS helper with a Service name and the chart context. The helper uses `namespaceOverride` or the release namespace. For the DNS domain, `global.clusterDomain` takes precedence over `clusterDomain` and the fallback is `cluster.local`.

```gotemplate
DATABASE_HOST: {{ include "common.service.dns" (list $ "database") | quote }}
```

With a release in namespace `apps` and the default domain, this renders `database.apps.svc.cluster.local`.

Merge named entries from a shared list and a chart-specific list with `common.mixins.merge-by-key`. The last entry with a given name replaces the whole earlier entry and keeps its position. The example renders `LOG_LEVEL=debug` followed by `LOG_FORMAT=json`.

```gotemplate
{{- $defaults := list (dict "name" "LOG_LEVEL" "value" "info") (dict "name" "LOG_FORMAT" "value" "json") }}
{{- $overrides := list (dict "name" "LOG_LEVEL" "value" "debug") }}
env:
  {{- include "common.mixins.merge-by-key" (dict "key" "name" "items" (list $defaults $overrides)) | nindent 2 }}
```

To sort a list of maps by a field, pass the list and the field name. Equal values retain their original order.

```gotemplate
{{- $sorted := include "common.mixins.transform.sortByKey" (list .Values.extraEnv "name") | fromYamlArray }}
```

Validate optional values at the top of a template. An omitted value passes the type check. A supplied value of the wrong kind fails even if it is empty, zero, or false.

```gotemplate
{{- include "common.validate.type.slice" .Values.extraEnv }}
{{- include "common.validate.type.map" .Values.image }}
```

## Helper reference

### Names, labels and capabilities

| Helper | Input and result |
| --- | --- |
| `common.name`, `common.fullname` | Chart context. Return the resource name, honoring `nameOverride` or `fullnameOverride`. |
| `common.namespace`, `common.clusterDomain` | Chart context. Return the configured namespace or DNS cluster domain. |
| `common.chart` | Chart context. Return the name and version for the `helm.sh/chart` label. |
| `common.labels.defaults`, `common.labels.selector` | Chart context. Return default metadata labels or stable selector labels. |
| `common.labels`, `common.annotations` | Chart context or a dictionary with `context` and `extra`. Return merged metadata. |
| `common.serviceAccountName` | Chart context. Use `serviceAccount.name`, the fullname when `serviceAccount.create` is enabled, or `default`. |
| `common.capabilities.kubeVersion` | Chart context. Precedence is `kubeVersion`, `global.kubeVersion`, then Helm's Kubernetes version. |
| `common.capabilities.ingress.apiVersion`, `common.capabilities.hpa.apiVersion`, `common.capabilities.pdb.apiVersion` | Chart context. Select the API version based on the effective Kubernetes version. |
| `common.compatibility.isOpenShift` | Chart context. Return `true` when the OpenShift security API is available, or an empty string. |
| `common.annotations.defaults` | Chart context. Return Helm release ownership annotations. |
| `common.service.dns` | `list $ "my-service"`. Return the Service's fully qualified DNS name. |
| `common.validate.type` | `list "kind" $value`. Validate a supplied value. Shortcuts are available under `common.validate.type.*` for `map`, `slice`, `string`, `int`, `int64`, `float64`, and `bool`. |
| `common.validate.required` | Value to check. Fail if the value is empty. |

### Images and mixins

| Helper | Input and result |
| --- | --- |
| `common.images.image` | `dict "image" .Values.image "context" $`. Build a reference from `registry`, `repository`, `tag` and `digest`. `global.imageRegistry` overrides `registry`, a digest takes precedence over a tag, and `appVersion` supplies the default tag. |
| `common.images.pullSecrets` | `dict "images" (list .Values.image) "context" $`. Combine and deduplicate `global.imagePullSecrets`, `imagePullSecrets` and each image's `pullSecrets`. Each list accepts names or objects with a `name` field. |
| `common.mixins.tpl` | `dict "value" $value "context" $`. Render a string or YAML-serialized value in the chart context. |
| `common.mixins.metadata.merge` | `dict "context" $ "sources" (list $global $local $resource)`. Render metadata sources and merge them with later sources taking precedence. |
| `common.mixins.merge`, `common.mixins.merge-map` | List of maps or YAML map strings. Deep-merge with earlier non-empty entries taking precedence. |
| `common.mixins.names.create`, `common.mixins.create-name` | String or list of name parts. Return a name truncated to 63 characters. |
| `common.mixins.dotify` | Map to flatten into dot-separated keys. Lists become JSON strings. |
| `common.mixins.template.checksum`, `common.mixins.template.checksum.map` | `list $ "/configmap.yaml"`. Return the trimmed template output's SHA-256 hash or an annotation map with a `checksum/<template>` key. A blank template yields an empty string or map. |
| `common.mixins.secretRef`, `common.mixins.secretRef.name`, `common.mixins.secretRef.key` | Dictionary with `secretName`, `key` and optional `contextRef`. Resolve the full Secret reference, its name or its key. |
| `common.mixins.merge-by-key` | `dict "key" "name" "items" (list $defaults $overrides)`. Merge entries by a string field, replacing duplicate entries in their original position. |
| `common.mixins.transform.sortByKey` | `list $items "name"`. Stably sort maps by the selected scalar field's string representation. |
| `common.mixins.secret.create` | Dictionary with optional `context`, `keys`, and `values`. Return `true` when a managed Secret is needed. A key mapped to a named existing Secret or explicitly assigned an empty value needs no managed entry. |
| `common.mixins.secret.name`, `common.mixins.secret.key` | Dictionary with existing Secret `context` and logical `key`. Use `secretName` and optional `secretKey` as managed fallbacks. |
