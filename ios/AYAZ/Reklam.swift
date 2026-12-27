import GoogleMobileAds
import UIKit
import UserMessagingPlatform

/// Ödüllü reklam yalnız oyuncu düğmeye basınca, ara reklam yalnız sürüşler arasında gösterilir (sıklığı oyun sınırlar). Kimlikler project.yml dosyasında.
@MainActor
final class Reklam: NSObject, FullScreenContentDelegate {
    var hazirlik: ((Bool) -> Void)?
    var bitti: ((Bool) -> Void)?
    var araHazirlik: ((Bool) -> Void)?

    private let birim = Bundle.main.object(forInfoDictionaryKey: "AyazOdulluReklam") as? String ?? ""
    private var reklam: RewardedAd?
    private var yuklendi = Date.distantPast
    private var bekle: TimeInterval = 15
    private var soruldu = false, basladi = false, yukleniyor = false, odul = false, acik = false
    private let omur: TimeInterval = 55 * 60 // yüklenen reklam bir saatte bayatlar

    // Avrupa'daki oyunculara Google'ın izin formu gösterilir; gerekmeyen ülkede hiçbir şey çıkmaz
    func baslat(_ ekran: UIViewController) {
        if soruldu { return }
        soruldu = true
        if birim.isEmpty { return }
        if birim.hasPrefix("ca-app-pub-3940256099942544") { ac(); return } // Google deneme kimliği
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { [weak self, weak ekran] _ in
            Task { @MainActor in
                if let ekran { try? await ConsentForm.loadAndPresentIfRequired(from: ekran) }
                if ConsentInformation.shared.canRequestAds { self?.ac() }
            }
        }
        if ConsentInformation.shared.canRequestAds { ac() }
    }

    private func ac() {
        if basladi { return }
        basladi = true
        MobileAds.shared.requestConfiguration.maxAdContentRating = .parentalGuidance
        MobileAds.shared.start { [weak self] _ in Task { @MainActor in self?.yukle(); self?.araYukle() } }
    }

    private func bayatsaAt() { if reklam != nil, Date().timeIntervalSince(yuklendi) > omur { reklam = nil } }

    func yukle() {
        bayatsaAt()
        if !basladi || yukleniyor || acik { return }
        if reklam != nil { hazirlik?(true); return }
        yukleniyor = true
        Task { @MainActor in
            do {
                let r = try await RewardedAd.load(with: birim, request: Request())
                r.fullScreenContentDelegate = self
                reklam = r; yuklendi = Date(); bekle = 15; yukleniyor = false
                hazirlik?(true)
            } catch {
                yukleniyor = false
                let b = bekle
                bekle = min(bekle * 2, 600)
                try? await Task.sleep(nanoseconds: UInt64(b * 1_000_000_000))
                yukle()
            }
        }
    }

    func goster(_ ekran: UIViewController) {
        bayatsaAt()
        guard let r = reklam, !acik else { hazirlik?(false); bitti?(false); yukle(); return }
        reklam = nil; odul = false; acik = true
        hazirlik?(false)
        r.present(from: ekran) { [weak self] in self?.odul = true }
    }

    // Sürüş arası kısa reklam
    private let araBirim = Bundle.main.object(forInfoDictionaryKey: "AyazAraReklam") as? String ?? ""
    private var ara: InterstitialAd?
    private var araYuklendi = Date.distantPast
    private var araYukleniyor = false

    func araYukle() {
        if ara != nil, Date().timeIntervalSince(araYuklendi) > omur { ara = nil }
        if !basladi || araYukleniyor || araBirim.isEmpty { return }
        if ara != nil { araHazirlik?(true); return }
        araYukleniyor = true
        Task { @MainActor in
            do {
                let r = try await InterstitialAd.load(with: araBirim, request: Request())
                r.fullScreenContentDelegate = self
                ara = r; araYuklendi = Date(); araYukleniyor = false
                araHazirlik?(true)
            } catch {
                araYukleniyor = false
                try? await Task.sleep(nanoseconds: 300 * 1_000_000_000)
                araYukle()
            }
        }
    }

    func araGoster(_ ekran: UIViewController) {
        guard let r = ara, !acik, Date().timeIntervalSince(araYuklendi) <= omur else { araHazirlik?(false); bitti?(false); araYukle(); return }
        ara = nil; odul = false; acik = true
        araHazirlik?(false)
        r.present(from: ekran)
    }

    private func kapandi(_ v: Bool) { if !acik { return }; acik = false; bitti?(v); yukle(); araYukle() }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) { kapandi(odul) }
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) { kapandi(false) }
}
