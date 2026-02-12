{{- define "spam2000.name" -}}{{ .Chart.Name }}{{- end }}
{{- define "spam2000.fullname" -}}{{ .Chart.Name }}{{- end }}
{{- define "spam2000.labels" -}}
app.kubernetes.io/name: {{ include "spam2000.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
{{- define "spam2000.selectorLabels" -}}
app.kubernetes.io/name: {{ include "spam2000.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
