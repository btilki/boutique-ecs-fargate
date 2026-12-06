# Ekran görüntüsü kontrol listesi — boutique-ecs-fargate

Birol’un önceki Boutique projelerinde uygulama 1–2 gün açık kaldığı için bazı kanıtlar kaçmıştı. Bu liste, **teardown (`terraform destroy`) öncesi** alınacak kanıtları faz faz hatırlatır.

**Kural:** Görüntü alındığında dosyayı `screenshots/` altına önerilen adla koy; README / proof bölümünde ilgili maddeye bağla. Gizli bilgi, hesap ID’si veya anahtar **görünürse kırp**.

**Durum sütunu:** ⬜ alınmadı · ✅ alındı · ➖ bu fazda bilinçli atlandı

---

## Faz 1 — Altyapı kurulumu (VPC, ALB, ECS cluster, ECR, OIDC)

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 1.1 | VPC → Your VPCs → Resource map | Custom VPC, 2 AZ, public/private subnet’ler, tek NAT (veya seçilen endpoint modeli), ALB yolu | `screenshots/01-vpc-resource-map.png` | Çok AZ’li ağ iskeleti |
| 1.2 | EC2 → Load Balancers | HTTPS listener’lı ALB; target group (frontend) healthy veya skeleton health | `screenshots/02-alb-listeners.png` | Edge TLS + ingress |
| 1.3 | ECS → Clusters | Fargate cluster; Container Insights açıksa görünür | `screenshots/03-ecs-cluster.png` | Fargate cluster var |
| 1.4 | ECR → Repositories | Boutique (veya hello) repo(lar); scan-on-push açık | `screenshots/04-ecr-repos.png` | Registry + tarama ayarı |
| 1.5 | IAM → Identity providers | GitHub OIDC provider; role trust’ta repo/branch pin (hesap ID kırp) | `screenshots/05-github-oidc-provider.png` | Static key yok; OIDC |
| 1.6 | Terminal / Terraform | `terraform plan` veya apply özeti (state backend hazır) — secret yok | `screenshots/06-terraform-apply-summary.png` | IaC ile kuruldu |

---

## Faz 2 — Boutique çekirdek (Service Connect + happy path)

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 2.1 | ECS → Services | frontend, productcatalog, cart, checkout, redis-cart (veya seçilen çekirdek) RUNNING | `screenshots/07-ecs-services-running.png` | Çok servisli Fargate |
| 2.2 | ECS → Service Connect / Cloud Map | Namespace ve servis adları bağlı | `screenshots/08-service-connect-namespace.png` | Keşif modeli |
| 2.3 | ECS → Task definition | Örnek revision; image digest; secrets from SM/SSM (değerler gizli) | `screenshots/09-task-definition-revision.png` | Digest + secrets wiring |
| 2.4 | Tarayıcı | Boutique frontend HTTPS; ana sayfa markası | `screenshots/10-frontend-https.png` | Canlı uygulama |
| 2.5 | Tarayıcı | Sepete ekle → checkout mutlu yolu | `screenshots/11-checkout-happy-path.png` | Uçtan uca iş akışı |

---

## Faz 3 — CI/CD (GitHub Actions + deploy)

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 3.1 | GitHub → Actions | `build-scan-push` (veya eşdeğer) yeşil run; Trivy adımı görünür | `screenshots/12-gha-build-scan-push.png` | Supply chain pipeline |
| 3.2 | GitHub → Actions | `deploy` yeşil run; OIDC ile AWS’e geçiş (log’da access key yok) | `screenshots/13-gha-deploy-oidc.png` | CI deploy + OIDC |
| 3.3 | ECS → Deployments / Events | Yeni task definition revision’ın servise yansıması | `screenshots/14-ecs-new-revision-deployed.png` | Revision tabanlı güncelleme |
| 3.4 | ECR → Image | Tag + digest; scan sonucu (CRITICAL fail politikası varsa not) | `screenshots/15-ecr-image-digest-scan.png` | Immutable image kanıtı |

---

## Faz 4 — Güvenlik taramaları

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 4.1 | GitHub Actions / CI log | Checkov veya tfsec plan gate (pass veya bilinen exception listesi) | `screenshots/16-checkov-tfsec-gate.png` | IaC güvenlik kapısı |
| 4.2 | GitHub Actions / CI log | Trivy image scan özeti | `screenshots/17-trivy-image-scan.png` | Container tarama |
| 4.3 | EC2 → Security Groups | ALB → frontend; dar Service Connect / task SG’leri (0.0.0.0/0 SSH yok) | `screenshots/18-security-groups.png` | Ağ least privilege |
| 4.4 | IAM → Roles | Task role ≠ execution role; minimum policy isimleri (JSON’u kırp) | `screenshots/19-task-vs-execution-roles.png` | Rol ayrımı |

---

## Faz 5 — Blue/green

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 5.1 | ECS → Service (frontend veya seçilen) | Blue/green deployment / traffic shift durumu | `screenshots/20-blue-green-in-progress.png` | Native (veya CodeDeploy) BG |
| 5.2 | ECS / ALB | Test traffic veya target group pair (blue/green) | `screenshots/21-blue-green-traffic-shift.png` | Trafik kaydırma |
| 5.3 | ECS / CloudWatch | Başarılı cutover **veya** alarm tetikli rollback (hangisi yaşandıysa) | `screenshots/22-blue-green-cutover-or-rollback.png` | İlerleme + geri dönüş |

---

## Faz 6 — İzleme / alarmlar

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 6.1 | CloudWatch → Log groups | Servis başına log group (örnek log satırı, PII yok) | `screenshots/23-cloudwatch-log-groups.png` | Merkezi log |
| 6.2 | CloudWatch → Container Insights / ECS | CPU/memory veya service metrikleri | `screenshots/24-container-insights.png` | Runtime metrik |
| 6.3 | CloudWatch → Alarms | 5xx / unhealthy / CPU alarmları (OK veya ALARM test) | `screenshots/25-cloudwatch-alarms.png` | Alarm seti |
| 6.4 | CloudWatch → Dashboards | Basit operasyon dashboard’u | `screenshots/26-cloudwatch-dashboard.png` | Operatör görünümü |
| 6.5 | X-Ray / ADOT (varsa) | Frontend (+1 servis) trace örneği | `screenshots/27-xray-or-adot-trace.png` | Tracing (opsiyonel) |

---

## Faz 7 — Load test / autoscaling

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 7.1 | Terminal / load tool | Loadgenerator veya k6/hey özeti (RPS) | `screenshots/28-load-test-run.png` | Yük üretildi |
| 7.2 | ECS → Service Auto Scaling | Scaling policy (CPU ve/veya ALB RequestCount) | `screenshots/29-ecs-autoscaling-policy.png` | Autoscaling tanımlı |
| 7.3 | ECS → Tasks / CloudWatch | Desired/running count artışı (scale-out) | `screenshots/30-autoscaling-scale-out.png` | Ölçekleme kanıtı |

---

## Faz 8 — Maliyet

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| 8.1 | Billing → Cost Explorer | Son günler; ECS/Fargate, ALB, NAT, ECR kırılımı (hesap ID kırp) | `screenshots/31-cost-explorer.png` | Maliyet bandı gerçeği |
| 8.2 | Not / README taslağı | Tahmini aylık band + “kısa pencere” notu (metin de yeterli) | `screenshots/32-cost-note-readme.png` | Teardown disiplini anlatımı |

---

## Teardown öncesi — son kontrol listesi

Destroy’a basmadan **hepsini** doğrula:

- [ ] Yukarıdaki fazlarda planlanan zorunlu ekran görüntüleri `screenshots/` altında (en az: VPC, ALB, ECS services, Service Connect, frontend HTTPS, checkout, GHA build, GHA deploy, Trivy/Checkov, blue/green, alarms, Cost Explorer)
- [ ] `terraform output` kaydı alındı (aşağıdaki “diğer kanıtlar”)
- [ ] CloudWatch dashboard JSON export alındı (varsa)
- [ ] GitHub Actions yeşil run linkleri not edildi
- [ ] Kısa demo videosu kaydı alındı (opsiyonel ama güçlü)
- [ ] Cost Explorer görüntüsü alındı
- [ ] README proof bölümü bu dosyalara linkli (veya taslak hazır)
- [ ] Destroy workflow / runbook adımları okundu; doğru workspace/account

**Sonra:** `terraform destroy` (veya manuel `workflow_dispatch` destroy) → destroy tamam ekranı → README’ye “reference (torn down)” notu.

| # | Konsol / araç | Tam olarak ne görünmeli | Önerilen dosya adı | README’de neyi kanıtlar |
|---|---------------|-------------------------|--------------------|-------------------------|
| T.1 | Terminal / GHA destroy | Destroy plan onayı sonrası başarılı destroy | `screenshots/33-terraform-destroy-complete.png` | Temiz teardown |
| T.2 | ECS / VPC konsol | Cluster/servis yok veya boş; VPC silinmiş / silinmek üzere | `screenshots/34-post-destroy-empty.png` | Kaynak kalmadı |

---

## Teardown öncesi — diğer kanıtlar (ekran dışı)

Bunları `screenshots/` yanında `docs/proof/` veya repo köküne yakın bir `proof/` klasöründe saklayabilirsin (secret yok):

| Kanıt | Nasıl | Önerilen ad / not | README’de neyi kanıtlar |
|-------|-------|-------------------|-------------------------|
| Terraform outputs | `terraform output -json > …` (hassas değer yoksa) | `proof/terraform-output.json` | Endpoint’ler, cluster adı (ID kırp) |
| CloudWatch dashboard | Console → Actions → export / dashboard JSON | `proof/cloudwatch-dashboard.json` | Dashboard yeniden üretilebilir |
| GHA run linkleri | Actions → Run → URL’leri listele | `proof/gha-run-links.md` | Tekrarlanabilir CI |
| Demo videosu | 60–120 sn: HTTPS → sepete ekle → checkout; BG isteğe bağlı | `proof/demo-boutique-ecs.mp4` (veya harici link) | Canlı mutlu yol |
| Cost Explorer | PNG zaten 8.1; isteğe bağlı CSV export | `proof/cost-explorer-export.csv` | Maliyet şeffaflığı |
| Alarm test notu | Hangi alarm nasıl tetiklendi (kısa markdown) | `proof/alarm-test-notes.md` | Operasyon olgunluğu |
| ADR + security.md | Commit’te güncel | repo `docs/` | Karar izi |

---

## Hızlı “bugün al” hatırlatıcıları

Canlı pencere kısa olacaksa öncelik sırası:

1. VPC map, ALB, ECS services, Service Connect  
2. Frontend HTTPS + checkout  
3. GHA build + deploy  
4. Trivy / Checkov  
5. Blue/green  
6. Alarms + dashboard  
7. Cost Explorer  
8. Output / dashboard export / run linkleri / (video)  
9. **Sonra** destroy  

Orijinal prompt pack ve Project store kopyası ile senkron tut; bu dosya hem proje klasöründe hem Project `docs/` altında bulunur.
