# cicd-lab2

작성자: Cursor Composer 2.5

검수자: owl094

---

Minikube에서 Kubernetes 배포·CI/CD(GitOps)를 연습하기 위한 저장소입니다.

`app/` 은 파이프라인 검증용 샘플 애플리케이션(HTTP `:8080`, `/actuator/health`)이며, 이 문서는 **배포·자동화** 위주로 정리합니다.

---

## 배포 방식 (택일)

`deploy/2a_k8s` 와 `deploy/2b_gitops` 는 **독립 시나리오**입니다. 순서 관계가 없으며, 한 방식을 쓸 때 다른 쪽 매니페스트·도구는 사용하지 않습니다.

| 방식                | 경로                                                                                         | 개요                                                                             |
| ------------------- | -------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| **A. 로컬 kubectl** | `deploy/2a_k8s/`                                                                             | 로컬 빌드 이미지 `my-app:v1` → Minikube 로드 → Deployment / Ingress              |
| **B. GitOps**       | `deploy/2b_gitops/` + [`.github/workflows/cd-gitops.yaml`](.github/workflows/cd-gitops.yaml) | 클러스터에 Argo 설치 → Application 등록 → CI가 GHCR·`rollout.yaml` 갱신 → 동기화 |

공통 전제: 클러스터 준비는 [`deploy/1_minikube/`](deploy/1_minikube/) 로 진행합니다.

네임스페이스 `deploy-lab` 를 두 경로가 공유할 수 있으나, 실습 시 **한 경로만** 적용하는 것을 권장합니다.

---

## `deploy/` 구조

```text
deploy/
├── 1_minikube/
│   ├── startup.sh          # minikube start, ingress·metrics-server 애드온
│   └── reset.sh            # minikube delete --all --purge
├── 2a_k8s/                 # 방식 A
│   ├── namespace.yaml
│   ├── app-v1.yaml
│   ├── ingress.yaml
│   └── setup.sh            # 이미지 로드 + 매니페스트 apply
└── 2b_gitops/              # 방식 B
    ├── rollout.yaml        # Argo Rollouts + Service (Git sync 대상)
    ├── argocd-app.yaml     # Argo CD Application (source.path: deploy/2b_gitops)
    ├── 1_setup.sh          # Argo Rollouts·Argo CD 설치 + Application apply
    ├── print_argocd_initial_pw.sh
    ├── 2_start-argocd-dashboard.sh
    ├── 3_start-argorollout-dashboard.sh
    └── 4_service-port-forward.sh
```

숫자 접두(`1_`, `2a_`, `2b_`)는 **공통 Minikube → kubectl 실습(2a) / GitOps(2b)** 를 구분합니다. `2a`와 `2b`는 병렬 선택지입니다.

```text
.
├── app/
├── .github/workflows/cd-gitops.yaml
├── deploy/                 # 위 트리
└── README.md
```

---

## 사전 요구 사항

| 구분                                                                                                                       | 방식 A | 방식 B                                                 |
| -------------------------------------------------------------------------------------------------------------------------- | ------ | ------------------------------------------------------ |
| Docker, Minikube, kubectl                                                                                                  | 필요   | 필요                                                   |
| Argo CD, Argo Rollouts                                                                                                     | 불필요 | `2b_gitops/1_setup.sh`로 설치하거나 동등하게 직접 설치 |
| [kubectl argo rollouts 플러그인](https://argo-rollouts.readthedocs.io/en/stable/installation/#kubectl-plugin-installation) | 불필요 | `3_start-argorollout-dashboard.sh` 사용 시             |
| GitHub Actions / GHCR                                                                                                      | 불필요 | `main` + `app/**` 변경 또는 `workflow_dispatch`        |

---

## 1. Minikube 준비 (`deploy/1_minikube`)

```bash
bash deploy/1_minikube/startup.sh
```

클러스터 삭제:

```bash
bash deploy/1_minikube/reset.sh
```

---

## 2. 방식 A — `deploy/2a_k8s`

GHCR·Argo 없이 **Deployment / Service / Ingress** 로 동작을 확인합니다.

```bash
docker build -t my-app:v1 ./app

cd deploy/2a_k8s
bash setup.sh
```

`setup.sh` 요약: `minikube image load my-app:v1` → `deploy-lab` Namespace → `app-v1.yaml` → `ingress.yaml`

```bash
kubectl get pods,svc,ingress -n deploy-lab
```

Ingress는 별도 터미널에서 `minikube tunnel` 후 `setup.sh` 하단 `curl` 주석 참고.

---

## 3. 방식 B — `deploy/2b_gitops`

방식 A의 `setup.sh`·`my-app:v1` 은 **사용하지 않습니다.** GHCR 이미지는 CI가 빌드·푸시하고, `rollout.yaml` 의 `image` 태그를 커밋합니다.

### 3.1 로컬 클러스터 셋업·UI (스크립트 순서)

`deploy/2b_gitops` 디렉터리에서 실행합니다 (`1_setup.sh` 마지막 줄이 `argocd-app.yaml` 상대 경로).

```bash
cd deploy/2b_gitops
bash 1_setup.sh
bash print_argocd_initial_pw.sh    # admin / 초기 비밀번호 (시크릿 존재 시)
```

| 스크립트                           | 역할                                                                           |
| ---------------------------------- | ------------------------------------------------------------------------------ |
| `1_setup.sh`                       | Argo Rollouts·Argo CD 공식 매니페스트 설치, `kubectl apply -f argocd-app.yaml` |
| `print_argocd_initial_pw.sh`       | `argocd-initial-admin-secret` 디코딩 출력                                      |
| `2_start-argocd-dashboard.sh`      | `https://localhost:8443` (port-forward `argocd-server:443`)                    |
| `3_start-argorollout-dashboard.sh` | `http://localhost:3100/rollouts` (kubectl argo rollouts 플러그인)              |
| `4_service-port-forward.sh`        | 앱 Service `localhost:18082` → `my-app-gitops-svc:80`                          |

`argocd-app.yaml` 은 Git path `deploy/2b_gitops` 와 같습니다. 동기화 시 `rollout.yaml` 과 함께 Application CR도 Git으로 관리될 수 있습니다.

- `repoURL` / `targetRevision`: fork·브랜치에 맞게 수정 후 push·sync

### 3.2 GitHub Actions

[`.github/workflows/cd-gitops.yaml`](.github/workflows/cd-gitops.yaml)

| Job                | 역할                                                                                  |
| ------------------ | ------------------------------------------------------------------------------------- |
| **test**           | Gradle 테스트, JUnit HTML 리포트 아티팩트                                             |
| **build-and-push** | 멀티 아키텍처 → GHCR (`sha-<7자리>`, `latest`)                                        |
| **update-gitops**  | `deploy/2b_gitops/rollout.yaml` 의 `image: ghcr.io/...` 치환 후 `[skip ci]` 커밋·푸시 |

### 3.3 워크로드

[`deploy/2b_gitops/rollout.yaml`](deploy/2b_gitops/rollout.yaml)

- **Argo Rollouts** Canary: `setWeight 50` → `pause 15s` → `setWeight 100`
- Service `my-app-gitops-svc`, GHCR 이미지, 프로브 `/actuator/health`

---

## 환경 변수 (컨테이너)

| 변수          | 방식 A (`app-v1`) | 방식 B (Rollout)                    |
| ------------- | ----------------- | ----------------------------------- |
| `APP_VERSION` | `v1`              | `gitops` (이미지 태그는 CI `sha-*`) |
| `APP_COLOR`   | —                 | `blue`                              |

`app/.env` 는 로컬 개발용이며 이미지에 포함하지 않습니다 (`.dockerignore`).
