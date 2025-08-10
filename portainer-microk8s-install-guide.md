# Complete Guide: Installing Portainer on MicroK8s

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Installation Steps](#installation-steps)
3. [Accessing Portainer](#accessing-portainer)
4. [Configuration Options](#configuration-options)
5. [Troubleshooting](#troubleshooting)
6. [Security Considerations](#security-considerations)
7. [Maintenance](#maintenance)

## Prerequisites

### System Requirements
- Ubuntu 18.04+ or other Linux distribution
- At least 2GB RAM
- 20GB free disk space
- Internet connection

### Software Requirements
- MicroK8s installed and running
- kubectl configured
- Helm (optional, for advanced deployments)

## Installation Steps

### Step 1: Verify MicroK8s Installation

First, ensure MicroK8s is properly installed and running:

```bash
# Check MicroK8s status
microk8s status

# Enable required addons
microk8s enable dns
microk8s enable storage
microk8s enable ingress

# Verify addons are enabled
microk8s status --wait-ready
```

### Step 2: Create Namespace for Portainer

```bash
# Create a dedicated namespace for Portainer
kubectl create namespace portainer

# Verify namespace creation
kubectl get namespaces | grep portainer
```

### Step 3: Create Persistent Volume Claim

Create a file named `portainer-pvc.yaml`:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: portainer-data
  namespace: portainer
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: microk8s-hostpath
```

Apply the PVC:

```bash
kubectl apply -f portainer-pvc.yaml
```

### Step 4: Deploy Portainer

Create a file named `portainer-deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: portainer
  namespace: portainer
  labels:
    app: portainer
spec:
  replicas: 1
  selector:
    matchLabels:
      app: portainer
  template:
    metadata:
      labels:
        app: portainer
    spec:
      containers:
      - name: portainer
        image: portainer/portainer-ce:latest
        ports:
        - containerPort: 9000
        volumeMounts:
        - name: portainer-data
          mountPath: /data
        - name: docker-sock
          mountPath: /var/run/docker.sock
        - name: k8s-config
          mountPath: /root/.kube
      volumes:
      - name: portainer-data
        persistentVolumeClaim:
          claimName: portainer-data
      - name: docker-sock
        hostPath:
          path: /var/run/docker.sock
      - name: k8s-config
        hostPath:
          path: /var/snap/microk8s/current/credentials/client.config
```

Apply the deployment:

```bash
kubectl apply -f portainer-deployment.yaml
```

### Step 5: Create Service

Create a file named `portainer-service.yaml`:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: portainer-service
  namespace: portainer
spec:
  type: NodePort
  selector:
    app: portainer
  ports:
  - port: 9000
    targetPort: 9000
    nodePort: 30000
```

Apply the service:

```bash
kubectl apply -f portainer-service.yaml
```

### Step 6: Create Ingress (Optional)

For external access, create an ingress:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: portainer-ingress
  namespace: portainer
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  rules:
  - host: portainer.yourdomain.com  # Replace with your domain
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: portainer-service
            port:
              number: 9000
```

Apply the ingress:

```bash
kubectl apply -f portainer-ingress.yaml
```

## Accessing Portainer

### Method 1: NodePort (Default)
```bash
# Get your node IP
kubectl get nodes -o wide

# Access via NodePort
http://YOUR_NODE_IP:30000
```

### Method 2: Port Forward
```bash
# Port forward to local machine
kubectl port-forward -n portainer service/portainer-service 9000:9000

# Access via localhost
http://localhost:9000
```

### Method 3: Ingress (if configured)
```bash
# Access via your domain
http://portainer.yourdomain.com
```

## Initial Setup

1. **First Access**: Navigate to the Portainer URL
2. **Create Admin User**: Set up your admin username and password
3. **Connect to Environment**: Choose "Kubernetes" as your environment
4. **Configure Access**: Use the kubeconfig file or service account

## Configuration Options

### Environment Variables
You can customize Portainer with environment variables:

```yaml
env:
- name: PORTAINER_EDGE
  value: "0"
- name: PORTAINER_EDGE_INSECURE_POLL
  value: "0"
- name: PORTAINER_AGENT_CLUSTER_ADDR
  value: "0.0.0.0:9001"
```

### Resource Limits
Add resource limits to the deployment:

```yaml
resources:
  requests:
    memory: "128Mi"
    cpu: "100m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### Security Context
Add security context for better security:

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 1000
  fsGroup: 1000
```

## Troubleshooting

### Common Issues

#### 1. Portainer Pod Not Starting
```bash
# Check pod status
kubectl get pods -n portainer

# Check pod logs
kubectl logs -n portainer deployment/portainer

# Check pod description
kubectl describe pod -n portainer <pod-name>
```

#### 2. PVC Issues
```bash
# Check PVC status
kubectl get pvc -n portainer

# Check PV status
kubectl get pv

# Check storage class
kubectl get storageclass
```

#### 3. Service Not Accessible
```bash
# Check service status
kubectl get svc -n portainer

# Check endpoints
kubectl get endpoints -n portainer portainer-service

# Test service connectivity
kubectl run test-pod --image=busybox --rm -it --restart=Never -- nslookup portainer-service.portainer.svc.cluster.local
```

#### 4. Permission Issues
```bash
# Check if MicroK8s addons are enabled
microk8s status

# Enable missing addons
microk8s enable dns storage ingress

# Check MicroK8s logs
microk8s logs
```

### Reset Portainer
If you need to reset Portainer:

```bash
# Delete all Portainer resources
kubectl delete namespace portainer

# Recreate namespace
kubectl create namespace portainer

# Reapply all manifests
kubectl apply -f portainer-pvc.yaml
kubectl apply -f portainer-deployment.yaml
kubectl apply -f portainer-service.yaml
```

## Security Considerations

### 1. Network Policies
Create network policies to restrict traffic:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: portainer-network-policy
  namespace: portainer
spec:
  podSelector:
    matchLabels:
      app: portainer
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: ingress-nginx
    ports:
    - protocol: TCP
      port: 9000
  egress:
  - to:
    - namespaceSelector: {}
    ports:
    - protocol: TCP
      port: 53
    - protocol: UDP
      port: 53
```

### 2. RBAC Configuration
Create a service account with minimal permissions:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: portainer-sa
  namespace: portainer
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: portainer-role
rules:
- apiGroups: [""]
  resources: ["nodes", "namespaces", "pods", "services"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["apps"]
  resources: ["deployments", "replicasets", "statefulsets"]
  verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: portainer-binding
subjects:
- kind: ServiceAccount
  name: portainer-sa
  namespace: portainer
roleRef:
  kind: ClusterRole
  name: portainer-role
  apiGroup: rbac.authorization.k8s.io
```

### 3. TLS/SSL Configuration
For production, configure TLS:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: portainer-tls
  namespace: portainer
type: kubernetes.io/tls
data:
  tls.crt: <base64-encoded-certificate>
  tls.key: <base64-encoded-private-key>
```

## Maintenance

### Backup Portainer Data
```bash
# Create backup of Portainer data
kubectl exec -n portainer deployment/portainer -- tar czf /tmp/portainer-backup.tar.gz /data

# Copy backup to local machine
kubectl cp portainer/portainer-pod:/tmp/portainer-backup.tar.gz ./portainer-backup.tar.gz
```

### Update Portainer
```bash
# Update to latest version
kubectl set image deployment/portainer portainer=portainer/portainer-ce:latest -n portainer

# Check rollout status
kubectl rollout status deployment/portainer -n portainer
```

### Monitor Portainer
```bash
# Check resource usage
kubectl top pods -n portainer

# Check logs
kubectl logs -f deployment/portainer -n portainer

# Check events
kubectl get events -n portainer --sort-by='.lastTimestamp'
```

### Cleanup
To completely remove Portainer:

```bash
# Delete all resources
kubectl delete namespace portainer

# Remove any remaining PVs
kubectl get pv | grep portainer | awk '{print $1}' | xargs kubectl delete pv
```

## Additional Resources

- [Portainer Documentation](https://docs.portainer.io/)
- [MicroK8s Documentation](https://microk8s.io/docs)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review MicroK8s logs: `microk8s logs`
3. Check Portainer logs: `kubectl logs -n portainer deployment/portainer`
4. Consult the official documentation
5. Join the Portainer community forums

---

**Note**: This guide assumes you have basic knowledge of Kubernetes and MicroK8s. Adjust the configurations according to your specific environment and security requirements.