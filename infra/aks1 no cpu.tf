# deployment for frontend component
resource "kubernetes_deployment" "frontend" {
  # metadata: name, labels and annotations
  metadata {
    name = "frontend-app"
    labels = {
      app = "todo-frontend"
    }
    annotations = {
      "prometheus.io/scrape" = "true"
      "prometheus.io/port"   = "3000"
    }
  }
  # spec describes desired state
  spec {
    # desired number of pods
    replicas = 2
    # what pods are managed by this deployment
    selector {
      match_labels = {
        app = "todo-frontend"
      }
    }
    # pod template defining the pod spec
    template {
      # labels on pods
      metadata {
        labels = {
          app = "todo-frontend"
        }
      }
      spec {
        # container definition within pod
        container {
          # container image/name and internal port
          image = "node:16"
          name  = "ui"
          port {
            container_port = 3000
          }

          # environment settings for container
          env {
            name  = "ENV"
            value = "production"
          }

          # check to mark pod ready
          readiness_probe {
            http_get {
              path = "/healthz"
              port = 3000
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          # periodic check to ensure container is alive
          liveness_probe {
            http_get {
              path = "/healthz"
              port = 3000
            }
            initial_delay_seconds = 15
            period_seconds        = 20
          }

          # resource specs for scheduling and cgroup enforcement
          resources {
            limits = {
              memory = "1Gi"
            }
            requests = {
              memory = "512Mi"
            }
          }
        }
      }
    }
  }
}