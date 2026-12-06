# INC-006: Kubernetes Service Unavailable

## Overview
The checkout API Pods were healthy, but the Kubernetes Service
could not route traffic to them.

## Symptoms
- Both Pods were Running and Ready.
- Service had a ClusterIP.
- Service had no endpoints.

## Investigation
Commands:
- kubectl get pods -l app=checkout-api
- kubectl get endpoints checkout-api-service
- kubectl get pods -l app=checkout-api --show-labels
- kubectl describe service checkout-api-service

Evidence:
- Pod label: app=checkout-api
- Service selector: app=checkouts-api
- Endpoints: <none>

## Root Cause
The Service selector contained a typo.
It used `checkouts-api` instead of `checkout-api`.

## Resolution
Corrected the Service selector in fixed-service.yaml.

## Verification
- Both Pods were Running and Ready.
- Service endpoints showed two Pod IP addresses.
- Service successfully discovered both replicas.

## Prevention
- Verify Service selectors against Pod labels.
- Check Service endpoints when troubleshooting connectivity.
- Include Service connectivity checks in deployment validation.

## Key Learnings
- A Service can have a ClusterIP but no endpoints.
- Services discover Pods through label selectors.
- Each matching Ready Pod becomes an endpoint.
- EndpointSlices are the modern Kubernetes discovery API.

## Files
- broken-deployment.yaml
- broken-service.yaml
- fixed-service.yaml
- README.md