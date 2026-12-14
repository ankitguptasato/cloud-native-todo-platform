# INC-019 — Kubernetes Ingress TLS and HTTPS

## Objective

Configure HTTPS for a Kubernetes application using NGINX Ingress, a TLS Secret, and a self-signed certificate. Verify HTTP-to-HTTPS redirection.

## Architecture

Client → NGINX Ingress Controller → TLS termination → Kubernetes Service → Application Pod

## 1. Generate a self-signed certificate

Generate the certificate and private key using OpenSSL inside Docker:

```powershell
$certDir = Join-Path $env:TEMP "k8s-ingress-tls"
New-Item -ItemType Directory -Force -Path $certDir | Out-Null

docker run --rm -v "${certDir}:/certs" alpine:3.21 sh -c "apk add --no-cache openssl >/dev/null && openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /certs/tls.key -out /certs/tls.crt -subj '/CN=todo.local' -addext 'subjectAltName=DNS:todo.local'"
```

## 2. Create the Kubernetes TLS Secret

```powershell
kubectl create secret tls todo-tls --cert="$certDir\tls.crt" --key="$certDir\tls.key" -n ingress-lab
```

Verify:

```powershell
kubectl describe secret todo-tls -n ingress-lab
```

The Secret type should be `kubernetes.io/tls`.

## 3. Configure Ingress TLS

The Ingress manifest references the TLS Secret:

```yaml
spec:
  tls:
    - hosts:
        - todo.local
      secretName: todo-tls
```

The Ingress and TLS Secret must be in the same namespace.

Enable HTTP-to-HTTPS redirection:

```yaml
nginx.ingress.kubernetes.io/ssl-redirect: "true"
```

Apply:

```powershell
kubectl apply -f labs/kubernetes/incidents/019-ingress-tls/ingress.yaml
```

## 4. Port-forward the Ingress Controller

HTTP:

```powershell
kubectl port-forward -n ingress-nginx deployment/ingress-nginx-controller 8080:80
```

HTTPS (in another terminal):

```powershell
kubectl port-forward -n ingress-nginx deployment/ingress-nginx-controller 8443:443
```

## 5. Verify HTTPS

```powershell
curl.exe -k -H "Host: todo.local" https://localhost:8443/
```

Verify the certificate using the generated certificate:

```powershell
$certPath = Join-Path $env:TEMP "k8s-ingress-tls\tls.crt"

curl.exe --cacert "$certPath" --resolve todo.local:8443:127.0.0.1 https://todo.local:8443/
```

Expected frontend response:

```html
<h1>Frontend Application</h1>
<p>Served through Kubernetes Ingress</p>
```

## 6. Verify HTTP-to-HTTPS redirect

```powershell
curl.exe -i -H "Host: todo.local" http://localhost:8080/
```

Expected response:

```text
HTTP/1.1 308 Permanent Redirect
Location: https://todo.local
```

The HTTP request is redirected to HTTPS.

## Key concepts learned

- Ingress TLS configuration
- Kubernetes TLS Secrets
- Certificate and private-key handling
- TLS termination
- Self-signed certificates and certificate trust
- HTTP-to-HTTPS redirection
- HTTP 308 Permanent Redirect
- NGINX Ingress Controller

## Production considerations

- Use certificates issued by a trusted Certificate Authority.
- Consider cert-manager for automated certificate issuance and renewal.
- Protect private keys and restrict Secret access using RBAC.
- Enable encryption at rest for Kubernetes Secrets.
- Never commit TLS private keys or generated certificates to Git.

## Incident result

**Status: Resolved**

Successfully configured HTTPS, verified certificate trust, tested frontend/backend routing, and confirmed HTTP-to-HTTPS redirection.
