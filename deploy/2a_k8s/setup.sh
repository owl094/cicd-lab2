# 1. Minikube 내부로 로컬 이미지 로드
minikube image load my-app:v1

# 2. Minikube 내부에 이미지가 들어왔는지 확인
minikube image ls

# 3. namespace 등록
kubectl apply -f namespace.yaml
kubectl get namespace deploy-lab

# 4. Deployments, Service 등록
kubectl apply -f app-v1.yaml
kubectl get pods -n deploy-lab

# 5. ingress 등록
kubectl apply -f ingress.yaml

# Service 및 Ingress 상태 확인
kubectl get svc,ingress -n deploy-lab

# 6. Minikube Tunnel 실행 (sudo Password 입력 필요)
# minikube tunnel

# 호출 테스트
# curl http://localhost/api/version