# Platform

Shared infrastructure for the labs.

```text
platform/
├── compose/   # Docker Compose stacks for lightweight services
├── minikube/  # minikube profiles, addons, and namespaces
├── helm/      # Helm charts and values
└── scripts/   # bootstrap, seeding, and cleanup scripts
```

## Rules

- Pin image tags and chart versions.
- Keep one profile or Compose project per lab to avoid resource contention.
- Do not bake secrets into images or manifests.
- Every service must have a health check and a documented port.
- `make down` must remove the resources created by `make up`.
