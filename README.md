# Portainer on MicroK8s - Complete Installation Guide

This repository contains a comprehensive guide and automation scripts for installing Portainer on MicroK8s.

## 📁 Files Overview

- **`portainer-microk8s-install-guide.md`** - Complete step-by-step installation guide
- **`install-portainer.sh`** - Automated installation script
- **`portainer-pvc.yaml`** - Persistent Volume Claim for data storage
- **`portainer-deployment.yaml`** - Portainer deployment configuration
- **`portainer-service.yaml`** - Service configuration for external access
- **`portainer-ingress.yaml`** - Optional ingress configuration

## 🚀 Quick Start

### Prerequisites
- MicroK8s installed and running
- kubectl configured
- Basic knowledge of Kubernetes

### Automated Installation
```bash
# Make script executable (if not already)
chmod +x install-portainer.sh

# Run the installation script
./install-portainer.sh
```

### Manual Installation
1. Follow the detailed guide in `portainer-microk8s-install-guide.md`
2. Apply the YAML files in order:
   ```bash
   kubectl apply -f portainer-pvc.yaml
   kubectl apply -f portainer-deployment.yaml
   kubectl apply -f portainer-service.yaml
   ```

## 🔗 Access Portainer

After installation, access Portainer via:
- **NodePort**: `http://YOUR_NODE_IP:30000`
- **Port Forward**: `kubectl port-forward -n portainer service/portainer-service 9000:9000`
- **Ingress**: `http://portainer.yourdomain.com` (if configured)

## 📚 Documentation

The complete guide includes:
- ✅ Prerequisites and system requirements
- ✅ Step-by-step installation instructions
- ✅ Multiple access methods
- ✅ Configuration options
- ✅ Security considerations
- ✅ Troubleshooting guide
- ✅ Maintenance procedures

## 🛠️ Troubleshooting

Common issues and solutions are covered in the main guide. Quick commands:

```bash
# Check pod status
kubectl get pods -n portainer

# View logs
kubectl logs -f deployment/portainer -n portainer

# Check service
kubectl get svc -n portainer

# Reset installation
kubectl delete namespace portainer
```

## 🔒 Security Notes

- The guide includes RBAC configuration for production use
- Network policies are provided for enhanced security
- TLS/SSL configuration examples are included
- Always review and adjust security settings for your environment

## 📖 Additional Resources

- [Portainer Documentation](https://docs.portainer.io/)
- [MicroK8s Documentation](https://microk8s.io/docs)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

---

**Note**: This guide is designed for MicroK8s environments. Adjust configurations as needed for your specific setup.