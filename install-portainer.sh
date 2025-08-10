#!/bin/bash

# Portainer Installation Script for MicroK8s
# This script automates the installation of Portainer on MicroK8s

set -e

echo "🚀 Starting Portainer installation on MicroK8s..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if MicroK8s is installed
if ! command -v microk8s &> /dev/null; then
    print_error "MicroK8s is not installed. Please install MicroK8s first."
    exit 1
fi

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    print_warning "kubectl not found. Attempting to use microk8s kubectl..."
    alias kubectl="microk8s kubectl"
fi

print_status "Checking MicroK8s status..."
microk8s status --wait-ready

print_status "Enabling required MicroK8s addons..."
microk8s enable dns
microk8s enable storage
microk8s enable ingress

print_status "Waiting for addons to be ready..."
microk8s status --wait-ready

print_status "Creating portainer namespace..."
kubectl create namespace portainer --dry-run=client -o yaml | kubectl apply -f -

print_status "Applying Persistent Volume Claim..."
kubectl apply -f portainer-pvc.yaml

print_status "Applying Portainer deployment..."
kubectl apply -f portainer-deployment.yaml

print_status "Applying Portainer service..."
kubectl apply -f portainer-service.yaml

print_status "Waiting for Portainer pod to be ready..."
kubectl wait --for=condition=ready pod -l app=portainer -n portainer --timeout=300s

print_status "Checking deployment status..."
kubectl get pods -n portainer

print_status "Getting service information..."
kubectl get svc -n portainer

# Get node IP for access
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
if [ -z "$NODE_IP" ]; then
    NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="ExternalIP")].address}')
fi

if [ -z "$NODE_IP" ]; then
    NODE_IP="localhost"
fi

echo ""
echo "🎉 Portainer installation completed successfully!"
echo ""
echo "📋 Access Information:"
echo "   • NodePort Access: http://$NODE_IP:30000"
echo "   • Port Forward: kubectl port-forward -n portainer service/portainer-service 9000:9000"
echo "   • Then access: http://localhost:9000"
echo ""
echo "🔧 Useful Commands:"
echo "   • Check status: kubectl get pods -n portainer"
echo "   • View logs: kubectl logs -f deployment/portainer -n portainer"
echo "   • Delete installation: kubectl delete namespace portainer"
echo ""
echo "⚠️  Important:"
echo "   • First time access will require admin user setup"
echo "   • Choose 'Kubernetes' as your environment type"
echo "   • Use the kubeconfig file for cluster access"
echo ""