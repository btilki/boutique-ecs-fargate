# AWS ECS Portföy Projesi Önerisi — Birol Tilki

**Hedef:** DevOps/Cloud iş başvurularında eksik kalan **Amazon ECS (Fargate)** deneyimini, mevcut Boutique serisiyle uyumlu, işveren dilinde anlatılabilir tek bir referans projeyle kapatmak.

**Kaynaklar:** [github.com/btilki](https://github.com/btilki) (5 public repo, 2026-12-06 itibarıyla), Almanya/AB odaklı DevOps ilanları (ECS/Fargate sık zorunlu; EKS çoğu zaman “bonus/özel durum”), AWS ECS Service Connect + native blue/green dokümantasyonu, portföy örnekleri (Terraform + OIDC + Fargate).

---

## 1. Mevcut portföy analizi

### 1.1 Repolar (özet)

| Repo | Odak | Bulut / orkestrasyon | CI | Olgunluk |
|------|------|----------------------|-----|----------|
| [boutique-gke-sre](https://github.com/btilki/boutique-gke-sre) | SRE: SLO, burn-rate, PagerDuty | GCP / GKE | GitHub Actions + WIF | Reference (torn down) |
| [boutique-aks-devsecops](https://github.com/btilki/boutique-aks-devsecops) | DevSecOps: Trivy, cosign, Kyverno | Azure / AKS | Azure DevOps OIDC | Reference (torn down) |
| [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) | GitOps: digest-only, Argo CD; **CI asla deploy etmez** | AWS / EKS | GitLab CI | Reference (torn down) |
| [feldmarkt-migration](https://github.com/btilki/feldmarkt-migration) | On-prem → AWS: MGN, DMS, RDS, EKS | AWS | GitHub Actions | Blueprint (uygulanmamış) |
| [platform-ops-python](https://github.com/btilki/platform-ops-python) | Platform CLI: digest promotion, SLO, tenant YAML | — | GitHub Actions | Alpha |

### 1.2 Güçlü yönler

- **Çok bulutlu tutarlı marka:** Aynı uygulama (Google Online Boutique) üzerinde GKE / AKS / EKS üçgeni; her bulutta ayrı “hikâye sütunu” (SRE / DevSecOps / GitOps).
- **IaC disiplini:** Terraform (HCL ağırlıklı), modüler yapı, teardown kültürü, “lived then torn down” kanıt modeli.
- **Supply chain:** Digest pin, Trivy, cosign, OIDC/WIF (uzun ömürlü anahtar yok).
- **GitOps olgunluğu:** Argo CD, Kyverno, Helm/Kustomize, “CI never deploys” kuralı.
- **SRE dili:** SLO kataloğu, multi-window burn-rate, runbook’lu alert, game day dürüstlüğü.
- **Dokümantasyon kalitesi:** README → architecture / security / ADRs / setup topics / proof screenshots — işveren ve teknik mülakat için güçlü sinyal.
- **Python:** `platform-ops-python` ile otomasyon/CLI yetkinliği (ilanlarda sık istenen dil).

### 1.3 Eksik / zayıf görünen yönler (iş ilanı perspektifi)

- **ECS / Fargate yok.** Almanya’daki birçok AWS DevOps ilanı ECS/Fargate’i birincil konteyner platformu olarak yazıyor; EKS’i “ağır workload / karmaşık scheduling” için saklıyor. Portföyde EKS var, ECS yok → “AWS container” iddiası eksik kalıyor.
- **AWS-native deploy hikâyesi yok.** EKS referansı bilerek GitOps’a kilitli (`CI never deploys`). İşverenlerin ECS tarafında beklediği şey genelde: ECR → task definition revision → rolling veya blue/green (CodeDeploy veya ECS native) → service update.
- **Service Connect / Cloud Map, ECS autoscaling, ALB target group çiftleri** gibi ECS’e özgü kavramlar portföyde görünmüyor.
- **Tek hesap / demo maliyet disiplini** var ama ECS Fargate + ALB saatlik maliyeti için ayrı bir “ucuz ama gerçekçi” blueprint henüz yok.
- **feldmarkt-migration** AWS migrasyon hikâyesini güçlendiriyor; yine de hedef platform EKS — ECS boşluğunu doldurmuyor.

**Sonuç:** Eksik parça “başka bir Kubernetes demosu” değil; **ECS Fargate üzerinde AWS-native bir platform referansı**.

---

## 2. Piyasada ECS ile yaygın proje tipleri

### 2.1 İş ilanlarında ne isteniyor?

Tipik beklenti paketi (Almanya / remote-EU örnekleri):

- Docker + **ECS Fargate** (bazen EC2 launch type de)
- Terraform (veya CDK)
- VPC, IAM least-privilege, Secrets Manager / SSM
- CI/CD: **GitHub Actions** veya GitLab CI; OIDC ile AWS auth
- ALB, autoscaling, CloudWatch alarmları
- Sık ekler: RDS, SQS/SNS, ElastiCache, X-Ray / OpenTelemetry
- EKS: “iyi olur” veya özel senaryo; birçok ilanda ECS birincil

### 2.2 Portföyde görülen ECS proje kalıpları

| Tip | Örnek | Artı | Eksi |
|-----|--------|------|------|
| **A. Canonical microservices (Online Boutique) → ECS** | Boutique’u Fargate’e taşımak | Multi-cloud karşılaştırma; Service Connect’e doğal uyum; marka sürekliliği | 11 servis maliyeti yüksek |
| **B. 2–3 küçük mikroservis** | Flask/Go + ALB path routing + S3/SQS | Ucuz, hızlı, ECS primitiflerine odaklı | “Gerçek iş yükü” algısı zayıf; Boutique serisiyle kopuk |
| **C. Tek monolotik API + blue/green** | Node/Spring + CodeDeploy | Blue/green ve CI/CD’yi net gösterir | Servis keşfi / mesh hikâyesi zayıf |
| **D. Zero-trust / PrivateLink ağır** | Boutique + Cognito + API GW + 0 NAT | Güçlü güvenlik sinyali | Kapsam şişer; maliyet ve süre artar; Boutique serisinin sade anlatımını bozar |

### 2.3 Online Boutique ECS için ideal mi?

**Evet — Birol için en iyi uygulama seçimi Online Boutique’tur.** Gerekçe:

1. **Portföy sürekliliği:** “Aynı e-ticaret demosunu GKE’de SRE, AKS’te DevSecOps, EKS’te GitOps, **ECS’te AWS-native Fargate platform** olarak işledim” cümlesi mülakatta çok güçlü.
2. **Karar verme yetkinliği:** İşveren “neden EKS değil ECS?” diye sorduğunda somut cevap: maliyet, operasyonel yük, AWS-native tooling, Service Connect yeterli olduğunda K8s şart değil.
3. **Service Connect / gRPC:** Boutique servisleri gRPC konuşur; Service Connect’in `appProtocol: grpc` desteği ve blue/green test traffic kuralları için doğal laboratuvar.
4. **Uygulama yazmaya gerek yok:** Odak platform mühendisliği kalır (Birol’un markasıyla uyumlu).

**Dikkat:** Tam 11 servisi sürekli açık tutmak pahalıdır. Strateji: **tam mimariyi kodla**, canlı kanıt için **kısa pencerede deploy + ekran görüntüsü + teardown** (mevcut Boutique repolarındaki “reference torn down” modeli).

---

## 3. Öneri: tek proje

### 3.1 Proje adı ve tez

**Önerilen repo adı:** `boutique-ecs-fargate`

**Tez (hard rule):**  
> Kubernetes yok. Git, imajı ve task definition revision’ını üretir; **ECS servis güncellemesi AWS-native yolla yapılır** (rolling + seçili serviste blue/green). Service Connect servisler arası keşif ve güvenli iletişim sağlar. CI, EKS referansındaki gibi “asla deploy etmez” demez — burada deploy **bilinçli olarak** pipeline’dadır; farkı ADR ile açıkla.

**Sütun (diğer Boutique’larla simetri):**

| Repo | Sütun |
|------|--------|
| boutique-gke-sre | SRE |
| boutique-aks-devsecops | DevSecOps |
| boutique-eks-gitops | GitOps (CI never deploys) |
| **boutique-ecs-fargate** | **AWS-native ECS platform (Fargate + Service Connect + blue/green)** |

### 3.2 Neden bu, neden alternatif değil?

- Boutique serisini tamamlar; “ECS eksiği” doğrudan kapanır.
- İlan diliyle birebir örtüşür (Fargate, ALB, Terraform, OIDC, CloudWatch).
- EKS reposuyla **çelişmez**, **karşılaştırır**: aynı uygulama, iki farklı AWS delivery modeli.

### 3.3 Kısa alternatifler (yapma / sonra)

1. **`ecs-two-service-platform`** (2 Flask servis + ALB + SQS): Daha ucuz ve hızlı; Boutique markasını bozar. Yalnızca zaman çok kısıtlıysa.
2. **AWS sample blue/green + Service Connect** üzerine ince bir sarmalayıcı: Öğrenme için iyi; özgün portföy sinyali zayıf.

---

## 4. Hedef mimari

Bölge: **`eu-central-1`** (mevcut AWS / Almanya uyumu).

```text
Internet
   │
   ▼
[ALB + ACM]  public subnets (multi-AZ)
   │
   ▼
[ECS Fargate] private subnets
   ├── frontend (ALB target)
   ├── productcatalog, cart, checkout, ... (Service Connect)
   └── redis-cart (ECS service veya ElastiCache — aşağıya bak)
   │
   ├── ECR (imajlar, scan-on-push)
   ├── Secrets Manager / SSM Parameter Store
   ├── CloudWatch Logs + Metrics + Alarms
   ├── X-Ray veya ADOT (OpenTelemetry)
   └── (opsiyonel) SQS/SNS ile checkout→email async
```

### 4.1 Bileşen kararları

| Bileşen | Karar | Gerekçe |
|---------|--------|---------|
| Compute | **ECS Fargate** (EC2 launch type yok) | İlanların birincil beklentisi; node yönetimi yok; teardown kolay |
| Ağ | Custom VPC, 2 AZ; public ALB; private tasks; **tek NAT** (maliyet) veya gateway/interface endpoint’lerle NAT’sız deneme (ileri faz) | HA ingress + düşük maliyet |
| Keşif | **ECS Service Connect** (+ Cloud Map namespace) | Modern ECS; gRPC; blue/green test traffic |
| Registry | **ECR**, imajlar `sha256` digest / immutable tag (`git-sha`) | Mevcut digest disipliniyle uyum |
| Secrets | **Secrets Manager** veya SSM SecureString; task definition `secrets` | ESO/Kyverno yok → ECS-native |
| Deploy | Varsayılan **rolling**; `frontend` (ve mümkünse 1 backend) için **ECS native blue/green** (Service Connect veya ALB traffic shift). Klasik **CodeDeploy blue/green** alternatif ADR olarak belgelenir | 2025–2026 AWS yönü native blue/green; CodeDeploy hâlâ ilanlarda geçer |
| Autoscaling | Service Auto Scaling: CPU + ALB RequestCount | Klasik ECS mülakat konusu |
| Redis | Faz 1: **redis-cart ECS görevi** (ucuz). Faz 2 (opsiyonel): ElastiCache | Maliyet; “managed cache” bilgisini ADR ile göster |
| RDS | **Gerekmez** (Boutique sepeti Redis) | Kapsam şişmesin; RDS ayrı bir cümleyle “bilinçli out of scope” |
| Edge TLS | ACM + HTTPS listener; HTTP→HTTPS redirect | Mevcut Boutique HTTPS hikâyesiyle uyum |

### 4.2 Güvenlik iskeleti

- Task execution role ≠ task role (least privilege).
- Security group: ALB → frontend; Service Connect portları servisler arası; 0.0.0.0/0 egress mümkün olduğunca daralt.
- GitHub Actions → AWS **OIDC** (repo + branch pin); static access key yok.
- ECR scan-on-push + CI’da Trivy; kritik bulguda fail.
- Checkov / tfsec Terraform plan’ında.
- Non-root container, read-only root filesystem mümkün olan imajlarda.

### 4.3 Gözlemlenebilirlik

- **CloudWatch Logs** (servis başına log group), Container Insights.
- **CloudWatch Alarms:** 5xx, hedef sağlık, CPU/memory, ALB latency.
- **Tracing:** ADOT sidecar veya X-Ray (frontend + 1–2 kritik servis yeterli).
- İsteğe bağlı (faz 3): AMP/AMG veya ECS’te Prometheus — ama CloudWatch-first daha “ECS native” ve ucuz.
- Basit SLO: browse availability (frontend 2xx oranı) — GKE SRE reposuna cross-link; burada hafif tut.

### 4.4 Maliyet ve teardown

- Hedef: canlı pencere **birkaç gün–2 hafta**; sonra destroy.
- Maliyet sürücüleri: ALB (saatlik), Fargate vCPU/GB, NAT, CloudWatch log retention.
- Önlemler: `desiredCount=1`, küçük task size (0.25–0.5 vCPU), log retention 7 gün, Fargate Spot (stateless servislerde), tek NAT, idle’da `terraform destroy`.
- README’de tahmini aylık maliyet bandı + “torn down” rozeti (diğer Boutique’larla aynı olgunluk dili).

---

## 5. IaC

**Terraform ≥ 1.9**, AWS provider güncel major — `boutique-eks-gitops` / `feldmarkt-migration` ile uyumlu.

Önerilen modül bölümü:

```text
terraform/
  modules/
    vpc/
    ecr/
    ecs_cluster/
    ecs_service/          # task def + service + SC + autoscaling + alarm stubs
    alb/
    iam_github_oidc/
    secrets/
  envs/
    ref/                  # tek ortam (dev/ref); stage/prod namespace oyunu şart değil
  backend/                # S3 + DynamoDB lock (bootstrap ayrı)
```

State: S3 + kilitleme. `terraform fmt`, `validate`, `plan` CI’da zorunlu.

---

## 6. CI/CD

**Öneri: GitHub Actions + OIDC**  
(Almanya ilanlarında yaygın; GKE ve platform-ops zaten GHA kullanıyor. EKS’teki GitLab CI çeşitliliği korunur; ECS için GHA daha “ilan uyumlu”.)

### 6.1 Pipeline iskeleti

1. **PR:** lint (shellcheck/actionlint), `terraform fmt -check`, `validate`, Checkov, (opsiyonel) tflint.
2. **main / path app:** matrix build → Trivy → cosign (isteğe bağlı, AKS/EKS ile süreklilik) → ECR push (digest).
3. **Deploy workflow (OIDC):** yeni task definition kaydı → `frontend` için blue/green (veya CodeDeploy) → diğer servislerde rolling `update-service` → health wait.
4. **Destroy workflow (manual `workflow_dispatch`):** ayrı IAM rolü, plan + onay sonrası destroy.

### 6.2 EKS ile bilinçli fark (mülakat altını çiz)

| | boutique-eks-gitops | boutique-ecs-fargate |
|--|---------------------|----------------------|
| Kaynak gerçeği | Git + Argo CD | Task definition + ECS service desired state |
| CI deploy | Hayır | Evet (OIDC ile sınırlı) |
| Progressive delivery | Argo Rollouts | ECS blue/green / CodeDeploy |
| Policy | Kyverno | IAM + SG + image scan (+ opsiyonel admission yok) |

Bu tablo CV ve LinkedIn’de “platform seçimi yapabilen mühendis” mesajını taşır.

---

## 7. Repo yapısı ve dokümantasyon

```text
boutique-ecs-fargate/
├── README.md
├── LICENSE
├── terraform/
├── services/                 # task def JSON/TF veya container defs; upstream Boutique imaj pinleri
├── .github/workflows/
│   ├── ci-terraform.yml
│   ├── build-scan-push.yml
│   ├── deploy.yml
│   └── destroy.yml
├── docs/
│   ├── architecture.md
│   ├── security.md
│   ├── operations.md
│   ├── guides/getting-started.md
│   ├── guides/setup/         # 01–N sıralı konular
│   ├── adr/
│   │   ├── 0001-fargate-not-ec2.md
│   │   ├── 0002-ci-deploys-unlike-eks-gitops.md
│   │   ├── 0003-service-connect.md
│   │   └── 0004-blue-green-native-vs-codedeploy.md
│   └── runbooks/teardown.md
├── assets/images/            # mimari diyagram + proof ekranları
└── tests/                    # terraform validate wrapper, policy checks
```

**README iskeleti (mevcut marka diliyle):** What this is → Where to start → Repo map → Architecture at a glance (mermaid) → Proof → Scope and limits → Tech stack → Related Boutique links.

**Mimari diyagram:** Mermaid + tek PNG (ALB → Fargate → Service Connect namespace → ECR/Secrets/CloudWatch).

---

## 8. Fazlara bölünmüş yol haritası

| Faz | Çıktı | “Bitti” kriteri |
|-----|--------|------------------|
| **0 — Karar** | ADR-0001…0004 taslakları, maliyet tavanı (€), teardown kuralı | Yazılı hard rule |
| **1 — İskelet** | VPC, ALB, ECS cluster, OIDC, ECR, bir “hello” servisi | HTTPS health 200 |
| **2 — Boutique çekirdek** | frontend + productcatalog + cart + checkout + redis-cart + Service Connect | Sepete ekle / checkout mutlu yolu |
| **3 — CI/CD** | Build-scan-push + deploy OIDC; digest/tag disiplini | Yeşil pipeline + yeni revision |
| **4 — Blue/green** | frontend (veya bir SC servisi) native blue/green + alarm rollback | Kanıt ekranı + runbook |
| **5 — Observability** | Container Insights, 3–5 alarm, basit dashboard, isteğe bağlı X-Ray/ADOT | Alarm test + screenshot |
| **6 — Sertleştirme** | Checkov gate, SG gözden geçirme, Spot, log retention, maliyet notu | security.md güncel |
| **7 — Kapanış** | Proof seti, teardown, README “reference (torn down)” | Destroy tamam; repo portföye hazır |

Kapsamı bilerek **tam 11 servise** Faz 2’de genişletmek opsiyoneldir; çekirdek 5+redis çoğu mülakat demosunu taşır. Kalan servisler (recommendation, currency, shipping, email, ad, payment, loadgenerator) Faz 2b olarak eklenebilir.

---

## 9. CV, portföy ve mülakat anlatımı

### 9.1 CV / LinkedIn tek satır

> Designed and operated a reference **AWS ECS Fargate** platform for Google Online Boutique: Terraform, Service Connect, ALB, ECR, GitHub Actions OIDC, Trivy, rolling + blue/green deployments, CloudWatch — completing a multi-cloud series alongside EKS GitOps, AKS DevSecOps, and GKE SRE.

### 9.2 Portföy README’de tek cümlelik fark

> Bu repo, aynı Boutique uygulamasının **Kubernetes/GitOps olmadan** AWS’nin birincil konteyner yolunda (ECS Fargate) nasıl koştuğunu gösterir.

### 9.3 Mülakat STAR iskeleti

- **Situation:** İşverenler ECS istiyor; portföyde yalnızca EKS vardı.
- **Task:** Üretim benzeri, düşük maliyetli, teardown’lu ECS referansı.
- **Action:** Fargate + Service Connect + OIDC CI deploy + blue/green; EKS’teki “CI never deploys” ile bilinçli karşılaştırma.
- **Result:** Multi-cloud Boutique serisi tamamlandı; ECS vs EKS tradeoff’larını kanıt ve ADR ile anlatabiliyorsun.

### 9.4 Sık sorulacak sorulara hazır cevaplar

- **Neden Fargate, neden EC2 launch type değil?** Operasyonel yük, patch, scaling — portföyde platform hikâyesi öncelikli.
- **Neden EKS değil?** Bu iş yükü için K8s control plane maliyeti/karmaşıklığı gereksiz; Service Connect yeterli. EKS’i GitOps/policy-heavy senaryoda zaten gösterdin.
- **CI neden burada deploy ediyor?** ECS’in native modeli bu; GitOps’u EKS’te kanıtladın. Araç dogmatizmi yok, bağlama göre seçim var.

---

## 10. Özet karar

| Soru | Cevap |
|------|--------|
| En iyi tek proje? | **`boutique-ecs-fargate`** — Online Boutique on ECS Fargate |
| Neden? | Portföy boşluğunu (ECS) kapatır, Boutique serisini tamamlar, ilanlarla örtüşür, EKS GitOps ile karşılaştırılabilir |
| IaC | Terraform (mevcut stil) |
| CI/CD | GitHub Actions + OIDC; Trivy/Checkov; ECR; ECS deploy; blue/green |
| Gözlem | CloudWatch (+ ADOT/X-Ray) |
| Maliyet | Kısa canlı pencere + teardown; küçük task’lar; tek NAT |

Bu doküman yalnızca öneridir; kod deposuna push veya PR açılmamıştır.
