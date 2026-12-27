# 3D Araba Yarışı: Car Racer, iOS projesi (4.2)

Mac gerekmez: GitHub'ın Mac'inde derlenir. `project.yml` Xcode projesini, `hazirla.sh` oyun dosyalarını hazırlar, `.github/workflows/ios.yml` derler ve istersen App Store Connect'e yükler.
Oyun dosyaları web sürümüyle aynıdır; ekstra olarak AdMob reklamı (ödüllü ve sürüş arası), App Store satın alması, eğimle direksiyon ve kaydın ikinci kopyası vardır.

- `ios` dalına her yüklemede deneme derlemesi olur; ekran görüntüsü ve satın alma testi `ios-sonuc` dalına yazılır. Apple'a bir şey gitmez.
- Uygulama kimliği: `com.eray.carracer` (Android ile aynı).

## Senin yapacakların (sırayla)
1. Apple Developer üyeliği: developer.apple.com, bireysel.
2. App Store Connect > Business: ücretli uygulama sözleşmesi, banka ve vergi bilgileri. Bunlar bitmeden satın alma ürünleri çalışmaz.
3. App Store Connect > Users and Access > Integrations > App Store Connect API: "Admin" yetkili bir anahtar oluştur, .p8 dosyasını indir (bir kez iner).
4. GitHub deposu > Settings > Secrets and variables > Actions: dört gizli değer ekle. Bunları sohbete yazma.
   - `ASC_KEY`: .p8 dosyasının içi, olduğu gibi
   - `ASC_KEY_ID`: Key ID
   - `ASC_ISSUER_ID`: Issuer ID
   - `TEAM_ID`: developer.apple.com > Membership'teki Team ID
5. developer.apple.com > Identifiers: `com.eray.carracer` kimliğini aç (In-App Purchase açık gelir). App Store Connect > yeni uygulama: iOS, Türkçe, aynı kimlik. Ad: **3D Araba Yarışı: Car Racer**. Doluysa sonuna küçük bir ek koy.
6. Uygulama içi ürünler (kimliklerin başında `com.eray.carracer.` olacak): `araba_sec`, `nakit_1`, `nakit_2`, `nakit_3`, `elmas_1`, `elmas_2`, `elmas_3` tüketilir; `vip_ikili` kalıcı.
7. AdMob'da iOS uygulaması ve iki reklam birimi aç; kimlikleri `project.yml` içindeki `GADApplicationIdentifier`, `AyazOdulluReklam`, `AyazAraReklam` satırlarına yaz. Deneme kimliğiyle mağazaya gönderme.
8. Actions > iOS > Run workflow, "yükle" açık. Sonra TestFlight'tan iPhone'u olan bir arkadaşına yolla.

## Mağaza bilgileri (hazır metin)
- Alt başlık: Gece sür, yan git, yıldız topla
- Kategori: Oyunlar > Yarış
- Anahtar kelimeler: drift,gece,modifiye,makas,polis,garaj,online,ralli,arena,sürüş,motor
- Tanıtım: Yağmurlu gecede direksiyon sende. Arabalar ve motosikletler, gece şehirleri ve dağ yolları, drift arenaları. Kariyerde patronları geç, trafikte makas at, polisten kaç, haftalık turnuvada dünyayla yarış ya da oda kurup arkadaşlarınla sür. Aracını motorundan iç döşemesine kadar kendin kur. İnternet yoksa da oynanır.
- Gizlilik adresi: https://aoidjfjf.github.io/ayaz/gizlilik.html
- Gizlilik soruları: kullanıcı kimliği (rastgele), oyun içeriği (rekor, takma ad) ve satın alma geçmişi = uygulama işlevi; AdMob için cihaz kimliği, reklam verisi, kullanım verisi, kaba konum ve tanılama = üçüncü taraf reklam. İzleme (tracking) = hayır.
- İnceleme notu: "Nicknames are filtered. Tap any other player's name in rankings, tournaments or online rooms to hide or report them."

## Red riski
- Bazı arabalar gerçek modelleri andırıyor. İsim ve logo yok, ama mağaza ya da marka sahibi itiraz edebilir.
