# --- 시작 ---
# 시작
minikube start --driver=docker --memory=4096 --cpus=2

# 상태 확인
minikube status

# kubectl 클러스터 컨텍스트 체크
kubectl config current-context

# kubectl 컨텍스트 전환
kubectl config use-context minikube

# --- 필요 애드온 활성화 ---
# 1. Nginx Ingress Controller 활성화
minikube addons enable ingress

# 2. Metrics Server 활성화 (Pod CPU/메모리 사용량 조회용)
minikube addons enable metrics-server

# 3. 활성화된 애드온 목록 확인
minikube addons list