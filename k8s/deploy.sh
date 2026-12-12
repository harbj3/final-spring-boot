#!/bin/bash
# deploy.sh
# Starts minikube, builds the webapp image, deploys everything
# for my final project, and then checks that it is all running.

# go to the folder this script is in (the k8s folder)
cd "$(dirname "$0")"

echo "===== Step 1: Starting minikube ====="
minikube start --driver=docker --memory=8192 --cpus=4

echo "===== Step 2: Building the webapp image ====="
cd ..
minikube image build -t final-webapp:1 .
cd k8s

echo "===== Step 3: ConfigMap, PV and PVC ====="
kubectl apply -f mysql-configmap.yaml
kubectl apply -f pv.yaml
kubectl apply -f pvc.yaml

echo "===== Step 4: MySQL ====="
kubectl apply -f mysql-deployment.yaml
kubectl rollout status deployment/mysql --timeout=300s

echo "===== Step 5: Nexus and Jenkins ====="
kubectl apply -f nexus-deployment.yaml
kubectl apply -f jenkins-deployment.yaml
kubectl rollout status deployment/nexus --timeout=300s
kubectl rollout status deployment/jenkins --timeout=300s

echo "===== Step 6: Webapp and its service ====="
kubectl apply -f webapp-deployment.yaml
kubectl apply -f service.yaml
kubectl rollout status deployment/webapp --timeout=300s

echo "===== Step 7: Checking everything ====="
echo "--- ConfigMaps ---"
kubectl get configmaps
echo "--- Deployments ---"
kubectl get deployments
echo "--- Services ---"
kubectl get services
echo "--- PV and PVC ---"
kubectl get pv,pvc
echo "--- Pods ---"
kubectl get pods

echo "===== Done! Webapp is at http://$(minikube ip):30080 ====="
