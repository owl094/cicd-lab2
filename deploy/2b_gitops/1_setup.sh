# --- Argo Rollouts 설치 ---
# 1. argo-rollouts 네임스페이스 생성
kubectl create namespace argo-rollouts

# 2. Argo Rollouts 컨트롤러 및 CRD 설치
kubectl apply --server-side -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml

# --- Argo CD 설치 ---
# 3. argocd 네임스페이스 생성
kubectl create namespace argocd

# 4. Argo CD 공식 설치 매니페스트 적용
kubectl apply --server-side -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# --- Argo CD Application 생성 ---
kubectl apply -f argocd-app.yaml