# Dashboards

Store Grafana dashboard JSON exports and Prometheus scrape configs here
if/when you set up a monitoring stack.

Suggested structure once you get there:

```
dashboards/
├── prometheus/
│   └── prometheus.yml
└── grafana/
    ├── homelab-overview.json
    └── docker-hosts.json
```

Export dashboards from Grafana via Share > Export > Save to file, and
commit the JSON here so they're version-controlled and reproducible if
you ever rebuild the monitoring stack.
