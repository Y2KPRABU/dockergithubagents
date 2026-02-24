# deployment resource for the API server in AKS
resource "kubernetes_deployment" "api_server" {
  # metadata holds name and labels/annotations
  metadata {
    name = "api-server"
    labels = {
      app = "todo-api"
    }
    annotations = {
      "prometheus.io/scrape" = "true"
      "prometheus.io/port"   = "8080"
    }
  }
  # spec defines the desired state of the deployment
  spec {
    # how many pod replicas to run
    replicas = 3
    # selector used by the deployment to find its pods
    selector {
      match_labels = {
        app = "todo-api"
      }
    }
    # pod template section describes the pod spec
    template {
      # labels applied to pods created by this deployment
      metadata {
        labels = {
          app = "todo-api"
        }
      }
      spec {
        # single container definition
        container {
          # container image and name
          image = "python:3.9-slim"
          name  = "main"
          # exposed port inside the pod
          port {
            container_port = 8080
          }

          # environment variables for the container
          env {
            name  = "ENV"
            value = "production"
          }

          # health check used by Kubernetes to know when container is ready
          readiness_probe {
            http_get {
              path = "/healthz"
              port = 8080
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          # liveness probe ensures container is still alive
          liveness_probe {
            http_get {
              path = "/healthz"
              port = 8080
            }
            initial_delay_seconds = 15
            period_seconds        = 20
          }

          # resource requirements for scheduling and runtime
          resources {
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
            requests = {
              cpu    = "250m"
              memory = "256Mi"
            }
          }
        }
      }
    }
  }
}