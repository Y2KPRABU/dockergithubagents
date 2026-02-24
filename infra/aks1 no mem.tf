resource "kubernetes_deployment" "data_processor" {
  metadata {
    name = "data-processor"
    labels = {
      app = "todo-worker"
    }
    annotations = {
      "prometheus.io/scrape" = "true"
      "prometheus.io/port"   = "8080"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "todo-worker"
      }
    }
    template {
      metadata {
        labels = {
          app = "todo-worker"
        }
      }
      spec {
        container {
          image = "python:3.9"
          name  = "worker"
          port {
            container_port = 8080
          }

          env {
            name  = "ENV"
            value = "production"
          }

          readiness_probe {
            http_get {
              path = "/healthz"
              port = 8080
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          liveness_probe {
            http_get {
              path = "/healthz"
              port = 8080
            }
            initial_delay_seconds = 15
            period_seconds        = 20
          }

          resources {
            limits = {
              cpu    = "1"
            }
            requests = {
              cpu    = "500m"
            }
          }
        }
      }
    }
  }
}