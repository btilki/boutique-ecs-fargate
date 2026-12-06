# Prompt setini bu projede nasıl kullanırım?

Kısa rehber — Birol Tilki, Mac yerel klasör: `Documents/projects/boutique-ecs-fargate`.

İngilizce teknik adımlar ve dosya adları için ayrıca: [../prompts/USAGE-GUIDE.md](../prompts/USAGE-GUIDE.md).

---

## 1. Cursor’da klasörü aç

1. Cursor → **File → Open Folder**
2. Şunu seç: `/Users/biroltilki/Documents/projects/boutique-ecs-fargate`
3. Workspace kökü bu klasör olmalı (prompt’lar `prompts/` altında zaten duruyor)

---

## 2. Project (coordinator) ile klasör ilişkisi

| Yer | Ne işe yarar |
|-----|----------------|
| **ECS Project** sohbeti (coordinator) | Planlama, görev takibi, öneri/doküman koordinasyonu |
| **Bu yerel klasör** | Kod, Terraform, GitHub Actions, ekran görüntüleri — asıl çalışma alanı |
| **Worker agent’lar** | Bu Mac’te bu klasörde dosya üretir/düzenler |

Özet: Project sohbetinde “ne yapılacak”ı konuş; “dosya nereye yazılacak” sorusunun cevabı her zaman bu klasördür.

---

## 3. Hangi sırayla hangi prompt?

Her adımda **yeni bir chat** aç, ilgili `.md` dosyasını chat’e sürükle (veya içeriğini yapıştır). Çıktıyı oku → **Approved** de → sonraki prompt’a geç. Birden fazla adımı sessizce peş peşe uygulatma.

| Sıra | Dosya | Ne üretir |
|------|--------|-----------|
| 1 | `prompts/pi/pi-master-prompt.md` | Oturum kuralları (standing) |
| 2 | `prompts/pi/pi-project-prompt.md` | `prompts/project-context.md` onayı |
| 3 | `prompts/pi/pi-repository-structure-prompt.md` | Klasör Layout |
| 4 | `prompts/pi/pi-architecture-prompt.md` | Mimari + ADR |
| 5 | `prompts/pi/pi-project-planning-prompt.md` | ROADMAP + plan |
| 6 | `prompts/pi/pi-documentation-prompt.md` | Doküman standardı |
| 7 | `prompts/pi/pi-readme-prompt.md` | Repo kök README (Setup’a link) |
| 8 | `prompts/pi/pi-setup-guide-prompt.md` | `docs/setup/` A→B→D |
| 8C | `prompts/fc/fc-implementation-prompt.md` | Bootstrap: **tek komut** döngüsü |
| 9 | `fc/fc-testing` → `security` → `code-review` → `documentation-review` | Milestone incelemeleri (READY sonrası) |
| 10 | `pf/` runbook → release → quality | Kapanış |

Detaylı İngilizce yürüyüş: `prompts/USAGE-GUIDE.md`.

---

## 4. Agent’ı nasıl çalıştırırsın?

1. Yeni chat aç.
2. İlk oturumda `pi-master-prompt.md`’yi yükle; agent’ın kuralları özetlemesini iste.
3. Sonraki chat’te sadece **sıradaki** prompt dosyasını ver.
4. Agent komut önerirse: **sen çalıştır**, çıktıyı yapıştır; agent bir sonraki adıma kendi başına geçmesin.
5. Kapıyı geçince `prompts/status-ledger.md` güncellensin (agent veya sen).
6. Cursor’u kapatıp açtıysan: önce ledger’ı okut, kaldığın yerden devam et.

---

## 5. İlk adım (bugün)

1. Bu klasörü Cursor’da aç.  
2. `prompts/pi/pi-master-prompt.md` ile başla.  
3. Ardından `pi-project-prompt.md` ile `project-context.md` taslağını onayla (ECS Fargate / Terraform / GHA zaten doldurulmuş).  
4. Ekran görüntüsü disiplini için [ekran-goruntusu-kontrol-listesi.md](ekran-goruntusu-kontrol-listesi.md) dosyasını yer imine al — teardown öncesi unutma.

Gizli anahtar / hesap kimliği yazma; remote push bu iskelette zorunlu değil.
