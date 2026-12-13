# INC-018 — Kubernetes Ingress HTTP Routing

## Objective
Configure Kubernetes Ingress to route HTTP requests to frontend and backend applications using hostname-based and path-based routing.

## Environment
- Kubernetes: Kind v1.37.0
- Ingress Controller: ingress-nginx v1.14.1
- Namespace: ingress-lab
- Hostname: todo.local

## Architecture

- Frontend Deployment and ClusterIP Service
- Backend Deployment and ClusterIP Service
- NGINX Ingress Controller
- Ingress resource: todo-ingress

## Initial Configuration

Created two applications:
- Frontend: serves a custom Frontend Application HTML page.
- Backend: serves a custom Backend API HTML page.

Created an Ingress resource with:
- `/` → frontend Service
- `/api` → backend Service

## Incident

The initial `/api` request returned HTTP 404.

### Investigation

Tested the backend directly:

`kubectl exec test-client -n ingress-lab -- curl -i http://backend/api`

The backend returned HTTP 404.

This confirmed that the Ingress could route traffic to the backend, but the backend NGINX server did not have an `/api` resource.

## Root Cause

The backend served its HTML page at `/`, while Ingress forwarded the original `/api` path.

## Resolution

Added NGINX Ingress annotations:

```yaml
nginx.ingress.kubernetes.io/use-regex: "true"
nginx.ingress.kubernetes.io/rewrite-target: /$2
```

Configured the backend path:

`/api(/|$)(.*)`

This rewrites:
- `/api` → `/`
- `/api/users` → `/users`

## Verification

| Request | Expected result | Actual result |
|---|---|---|
| `/` | Frontend Application | HTTP 200 |
| `/api` | Backend API | HTTP 200 |
| `/api/users` | Backend users endpoint | HTTP 404 |
| Direct backend `/users` | Backend users endpoint | HTTP 404 |

The final two 404 responses were expected because the sample NGINX application does not implement a `/users` endpoint.

## Key Learnings

1. Ingress is an API resource; the Ingress Controller implements the routing.
2. Services provide stable endpoints for backend applications.
3. Host-based routing uses the HTTP Host header.
4. Path-based routing directs traffic using URL paths.
5. URL rewriting modifies the path before forwarding it.
6. An HTTP 404 does not automatically indicate an Ingress failure.
7. Always test the backend directly when troubleshooting HTTP errors.

## Cleanup

Resources can be removed using:

`kubectl delete namespace ingress-lab`

The ingress-nginx controller is installed separately in `ingress-nginx` and is not removed by deleting this namespace.