#!/usr/bin/env bash
set -euo pipefail

TAG="${1:-v1.0.0}"
CLUSTER="${KIND_CLUSTER:-cka}"
FRONTEND_IMG="srinutechguru/cap01-frontend:${TAG}"
BACKEND_IMG="srinutechguru/cap01-backend:${TAG}"

echo "[1/3] Building frontend & backend images (${TAG})..."
docker build -t "${FRONTEND_IMG}" ./app/frontend
docker build -t "${BACKEND_IMG}" ./app/backend

echo "[2/3] Loading images into KinD cluster '${CLUSTER}'..."
kind load docker-image "${FRONTEND_IMG}" --name "${CLUSTER}"
kind load docker-image "${BACKEND_IMG}" --name "${CLUSTER}"

echo "[3/3] Done! Ready for Kustomize deploy."
