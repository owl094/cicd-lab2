# --- Argo CD 웹 UI 실행 ---
# Argo CD 웹 UI(argocd-server 서비스의 443 포트)를 로컬 PC의 8443 포트로 연결
kubectl port-forward svc/argocd-server -n argocd 8443:443

# 대시보드 접속: https://localhost:8443