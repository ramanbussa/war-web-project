#!/bin/bash

# ==========================================
# AUTOMATIC GRAFANA DASHBOARD CREATION
# Kubernetes + Nginx + MyWarWeb
# ==========================================

GRAFANA="${GRAFANA:-}"
USER="${GRAFANA_USER:-admin}"
PASS="${GRAFANA_PASSWORD:-admin123}"

if [ -z "$GRAFANA" ]; then
    if curl -fsS "http://localhost:3001/api/health" >/dev/null 2>&1; then
        GRAFANA="http://localhost:3001"
    elif curl -fsS "http://localhost:3002/api/health" >/dev/null 2>&1; then
        GRAFANA="http://localhost:3002"
    else
        GRAFANA="http://localhost:3001"
    fi
fi

echo "Checking Grafana..."

if ! curl -fsS "$GRAFANA/api/health" >/dev/null; then
    echo "ERROR: Grafana is not reachable at $GRAFANA"
    echo "Run: kubectl port-forward svc/grafana-service 3001:3000 -n monitoring"
    exit 1
fi

# Get Prometheus datasource UID
DS_UID=$(curl -fsS -u "$USER:$PASS" "$GRAFANA/api/datasources" |
sed -n 's/.*"uid":"\([^"]*\)".*"type":"prometheus".*/\1/p' | head -1)

if [ -z "$DS_UID" ]; then
    echo "ERROR: Prometheus datasource not found."
    exit 1
fi

echo "Prometheus datasource: $DS_UID"

# ==========================================
# 1. KUBERNETES CLUSTER DASHBOARD
# ==========================================

cat > kubernetes-dashboard.json <<EOF
{
  "dashboard": {
    "id": null,
    "uid": "kubernetes-lab-overview",
    "title": "Kubernetes Cluster Overview",
    "tags": ["kubernetes"],
    "timezone": "browser",
    "schemaVersion": 41,
    "version": 0,
    "refresh": "15s",
    "panels": [
      {
        "id": 1,
        "title": "Total Pods",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":0,"y":0,"w":6,"h":5},
        "targets": [{"expr":"count(kube_pod_info)","refId":"A"}]
      },
      {
        "id": 2,
        "title": "Running Pods",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":6,"y":0,"w":6,"h":5},
        "targets": [{"expr":"sum(kube_pod_status_phase{phase=\"Running\"})","refId":"A"}]
      },
      {
        "id": 3,
        "title": "Deployments",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":12,"y":0,"w":6,"h":5},
        "targets": [{"expr":"count(kube_deployment_spec_replicas)","refId":"A"}]
      },
      {
        "id": 4,
        "title": "Pods by Namespace",
        "type": "timeseries",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":0,"y":5,"w":12,"h":8},
        "targets": [{"expr":"count by (namespace) (kube_pod_info)","legendFormat":"{{namespace}}","refId":"A"}]
      },
      {
        "id": 5,
        "title": "Deployment Replicas",
        "type": "timeseries",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":12,"y":5,"w":12,"h":8},
        "targets": [{"expr":"kube_deployment_status_replicas_available","legendFormat":"{{deployment}}","refId":"A"}]
      }
    ]
  },
  "overwrite": true
}
EOF

# ==========================================
# 2. NGINX APPLICATION DASHBOARD
# ==========================================

cat > nginx-dashboard.json <<EOF
{
  "dashboard": {
    "id": null,
    "uid": "nginx-application-monitoring",
    "title": "Nginx Application Monitoring",
    "tags": ["nginx","application"],
    "timezone": "browser",
    "schemaVersion": 41,
    "version": 0,
    "refresh": "15s",
    "panels": [
      {
        "id": 1,
        "title": "Desired Replicas",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":0,"y":0,"w":6,"h":5},
        "targets": [{"expr":"kube_deployment_spec_replicas{namespace=\"default\",deployment=\"nginx\"}","refId":"A"}]
      },
      {
        "id": 2,
        "title": "Available Replicas",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":6,"y":0,"w":6,"h":5},
        "targets": [{"expr":"kube_deployment_status_replicas_available{namespace=\"default\",deployment=\"nginx\"}","refId":"A"}]
      },
      {
        "id": 3,
        "title": "Nginx Pod Count",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":12,"y":0,"w":6,"h":5},
        "targets": [{"expr":"count(kube_pod_info{namespace=\"default\",pod=~\"nginx-.*\"})","refId":"A"}]
      },
      {
        "id": 4,
        "title": "Nginx Pod Status",
        "type": "timeseries",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":0,"y":5,"w":12,"h":8},
        "targets": [{"expr":"kube_pod_status_phase{namespace=\"default\",pod=~\"nginx-.*\"}","legendFormat":"{{pod}} - {{phase}}","refId":"A"}]
      },
      {
        "id": 5,
        "title": "Nginx Container Restarts",
        "type": "timeseries",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":12,"y":5,"w":12,"h":8},
        "targets": [{"expr":"kube_pod_container_status_restarts_total{namespace=\"default\",pod=~\"nginx-.*\"}","legendFormat":"{{pod}}","refId":"A"}]
      }
    ]
  },
  "overwrite": true
}
EOF

# ==========================================
# 3. MYWARWEB APPLICATION DASHBOARD
# ==========================================

cat > mywarweb-dashboard.json <<EOF
{
  "dashboard": {
    "id": null,
    "uid": "mywarweb-monitoring",
    "title": "MyWarWeb Application Monitoring",
    "tags": ["kubernetes","mywarweb","application"],
    "timezone": "browser",
    "schemaVersion": 41,
    "version": 0,
    "refresh": "15s",
    "panels": [
      {
        "id": 1,
        "title": "Desired Replicas",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":0,"y":0,"w":6,"h":5},
        "targets": [{"expr":"kube_deployment_spec_replicas{namespace=\"dev\",deployment=\"mywarweb-deployment\"}","refId":"A"}]
      },
      {
        "id": 2,
        "title": "Available Replicas",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":6,"y":0,"w":6,"h":5},
        "targets": [{"expr":"kube_deployment_status_replicas_available{namespace=\"dev\",deployment=\"mywarweb-deployment\"}","refId":"A"}]
      },
      {
        "id": 3,
        "title": "Total Application Pods",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":12,"y":0,"w":6,"h":5},
        "targets": [{"expr":"count(kube_pod_info{namespace=\"dev\",pod=~\"mywarweb-deployment-.*\"})","refId":"A"}]
      },
      {
        "id": 4,
        "title": "Running Application Pods",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":18,"y":0,"w":6,"h":5},
        "targets": [{"expr":"sum(kube_pod_status_phase{namespace=\"dev\",pod=~\"mywarweb-deployment-.*\",phase=\"Running\"})","refId":"A"}]
      },
      {
        "id": 5,
        "title": "Container Restarts - Last Hour",
        "type": "stat",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":0,"y":5,"w":12,"h":7},
        "targets": [{"expr":"sum(increase(kube_pod_container_status_restarts_total{namespace=\"dev\",pod=~\"mywarweb-deployment-.*\"}[1h]))","refId":"A"}]
      },
      {
        "id": 6,
        "title": "MyWarWeb Pod Status",
        "type": "timeseries",
        "datasource": {"type":"prometheus","uid":"$DS_UID"},
        "gridPos": {"x":12,"y":5,"w":12,"h":7},
        "targets": [{"expr":"kube_pod_status_phase{namespace=\"dev\",pod=~\"mywarweb-deployment-.*\"}","legendFormat":"{{pod}} - {{phase}}","refId":"A"}]
      }
    ]
  },
  "overwrite": true
}
EOF

# ==========================================
# CREATE ALL DASHBOARDS
# ==========================================

create_dashboard() {
    NAME="$1"
    FILE="$2"

    echo ""
    echo "Creating $NAME dashboard..."

    if ! curl -fsS -u "$USER:$PASS" \
      -H "Content-Type: application/json" \
      -X POST "$GRAFANA/api/dashboards/db" \
      --data-binary "@$FILE"; then
        echo "ERROR: Failed to create $NAME dashboard."
        return 1
    fi

    echo ""
}

create_dashboard "Kubernetes Cluster Overview" "kubernetes-dashboard.json" || exit 1
create_dashboard "Nginx Application Monitoring" "nginx-dashboard.json" || exit 1
create_dashboard "MyWarWeb Application Monitoring" "mywarweb-dashboard.json" || exit 1

echo ""
echo "=========================================="
echo "ALL GRAFANA DASHBOARDS CREATED"
echo "=========================================="

echo "Kubernetes: $GRAFANA/d/kubernetes-lab-overview"
echo "Nginx:      $GRAFANA/d/nginx-application-monitoring"
echo "MyWarWeb:   $GRAFANA/d/mywarweb-monitoring"
