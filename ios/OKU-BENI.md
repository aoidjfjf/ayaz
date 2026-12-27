# 3D Araba Yarışı: Car Racer, iOS projesi

Mac gerekmez: GitHub'ın Mac'inde derlenir. `project.yml` Xcode projesini, `hazirla.sh` oyun dosyalarını hazırlar, `.github/workflows/ios.yml` derler ve istersen App Store Connect'e yükler.
Oyun dosyaları web sürümüyle aynıdır; ekstra olarak AdMob ödüllü reklam, eğimle direksiyon ve kaydın ikinci kopyası vardır.

## Durum
- Oyun tarafındaki köprü (reklam, eğim, kayıt yedeği) tarayıcıda denendi, çalışıyor.
- Swift kodu henüz gerçek bir Mac'te derlenmedi. İlk iş: Actions > iOS > Run workflow, "yükle" kapalı. Simülatör ekran görüntüsü "deneme" adıyla çıkar.

## Senin yapacakların
1. App Store Connect > Users and Access > Integrations > App Store Connect API: "Admin" yetkili bir anahtar oluştur, .p8 dosyasını indir (bir kez iner).
2. GitHub deposu > Settings > Secrets and variables > Actions: dört gizli değer ekle.
   - `ASC_KEY`: .p8 dosyasının içi, olduğu gibi
   - `ASC_KEY_ID`: Key ID
   - `ASC_ISSUER_ID`: Issuer ID
   - `TEAM_ID`: developer.apple.com > Membership'teki Team ID
   Bunları sohbete yazma.
3. developer.apple.com > Identifiers: `com.ayazoyun.ayaz` kimliğini aç. App Store Connect > My Apps > yeni uygulama: iOS, Türkçe, aynı kimlik. Ad: **3D Araba Yarışı: Car Racer** (26 harf, sınır 30). Doluysa sonuna küçük bir ek koy, örneğin "3D Araba Yarışı: Car Racer TR".
4. Actions > iOS > Run workflow, "yükle" açık. 10-30 dakika sonra TestFlight'ta görünür. iPhone'u olan bir arkadaşına TestFlight'tan yolla.
5. AdMob'da iOS uygulaması ve ödüllü reklam birimi aç; iki kimliği `project.yml` içindeki `GADApplicationIdentifier` ve `AyazOdulluReklam` satırlarına yaz. Deneme kimliğiyle mağazaya gönderme.
6. `gizlilik.html` içine e-postanı yaz; adresi mağaza sayfasında istenir.

## Mağaza bilgileri (hazır metin)
- Alt başlık: Gece sür, yan git, yıldız topla
- Kategori: Oyunlar > Yarış
- Anahtar kelimeler: drift,gece,modifiye,makas,polis,garaj,online,ralli,arena,sürüş,oyunu
- Tanıtım: Yağmurlu gecede direksiyon sende. 48 araba, gece şehirleri ve dağ yolları, iki drift arenası. Kariyerde patronları geç, trafikte makas at, polisten kaç, haftalık turnuvada dünyayla yarış ya da oda kurup arkadaşlarınla sür. Arabanı motorundan iç döşemesine kadar kendin kur. Zorla çıkan reklam yok; internet yoksa da oynanır.
- Gizlilik soruları: kullanıcı kimliği (rastgele) ve oyun içeriği (rekor, takma ad) = uygulama işlevi; AdMob için cihaz kimliği, reklam verisi, kullanım verisi, kaba konum ve tanılama = üçüncü taraf reklam. İzleme (tracking) = hayır.

## Red yememek için riskler
- Takma adlar başkalarına görünür. Apple; kötü ad süzgeci, bildirme ve engelleme isteyebilir. Şu an yalnız sunucuda silme var.
- Bazı arabalar gerçek modelleri andırıyor. İsim ve logo yok, ama marka sahibi ya da mağaza itiraz edebilir.
