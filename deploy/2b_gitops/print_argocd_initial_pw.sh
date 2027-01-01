# --- Argo CD 초기 비밀번호 조회 ---
# 1. Base64로 인코딩된 비밀번호 조회
b64=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}")

# 2. UTF-8 평문 비밀번호로 디코딩하여 출력
admin_pw=$(printf '%s' "$b64" | base64 --decode)
echo "Argo CD admin 초기 비밀번호: ${admin_pw}"