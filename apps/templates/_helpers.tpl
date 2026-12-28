{{- define "apps.syncPolicy" -}}
automated:
  prune: true
  selfHeal: true
# Retries cover CRDs that another application has not installed yet.
retry:
  limit: 20
  backoff:
    duration: 10s
    factor: 2
    maxDuration: 1m
syncOptions:
  - CreateNamespace=true
  - ServerSideApply=true
  - SkipDryRunOnMissingResource=true
{{- end }}
