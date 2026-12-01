{{- define "web-app.selectorLabels" -}}
app.kubernetes.io/name: {{ .Release.Name }}
{{- end }}

{{- define "web-app.labels" -}}
{{ include "web-app.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Volumes are ReadWriteOnce, so a project with volumes runs a single pod. */}}
{{- define "web-app.hpaEnabled" -}}
{{- if and .Values.hpa.enabled (not .Values.volumes) }}true{{ end }}
{{- end }}
