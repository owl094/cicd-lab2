# --- Service 포트 포워딩 ---
kubectl port-forward svc/my-app-gitops-svc -n deploy-lab 18082:80