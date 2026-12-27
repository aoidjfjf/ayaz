import Foundation
import StoreKit
import UIKit

/// App Store satın alma köprüsü (StoreKit 2). Para, elmas ve araba oyunun kaydına yazılır;
/// oyun "teslim" deyince işlem kapatılır. Araya kopma girerse bir sonraki açılışta tamamlanır.
@MainActor
final class Satis {
    var js: ((String) -> Void)?

    static let onEk = "com.eray.carracer."
    static let kalici: Set<String> = ["vip_ikili"]
    static let urunler = ["araba_sec", "vip_ikili", "nakit_1", "nakit_2", "nakit_3", "elmas_1", "elmas_2", "elmas_3"]

    private var bilgi: [String: Product] = [:]
    private var bekleyen: [String: Transaction] = [:]
    private var dinleyen: Task<Void, Never>?

    deinit { dinleyen?.cancel() }

    func basla() {
        dinleyen = Task { [weak self] in
            for await s in Transaction.updates { self?.bildir([s]) } // onay bekleyen ya da başka cihazdan gelen
        }
    }

    func yenile() {
        Task {
            await fiyatlar()
            var l: [VerificationResult<Transaction>] = []
            for await s in Transaction.unfinished { l.append(s) }
            for await s in Transaction.currentEntitlements { l.append(s) }
            bildir(l)
        }
    }

    /// Oyuncu "geri yükle" deyince: Apple hesabını sorabilir, o yüzden açılışta çağrılmaz.
    func geriYukle() { Task { try? await AppStore.sync(); yenile() } }

    private func fiyatlar() async {
        guard let l = try? await Product.products(for: Self.urunler.map { Self.onEk + $0 }) else { return }
        var c: [[String]] = []
        for p in l { let id = String(p.id.dropFirst(Self.onEk.count)); bilgi[id] = p; c.append([id, p.displayPrice]) }
        yolla("AYAZ_MAGAZA_FIYAT", c)
    }

    func al(_ id: String, _ sahne: UIWindowScene?) {
        Task {
            if bilgi[id] == nil { await fiyatlar() }
            guard let p = bilgi[id] else { olmadi("hata"); return }
            do {
                switch try await p.purchase() {
                case .success(let s): if case .verified = s { bildir([s]) } else { olmadi("hata") }
                case .userCancelled: olmadi("iptal")
                case .pending: olmadi("bekliyor")
                @unknown default: olmadi("hata")
                }
            } catch { olmadi("hata") }
        }
    }

    func teslim(_ jeton: String) {
        guard let t = bekleyen.removeValue(forKey: jeton) else { return }
        Task { await t.finish() }
    }

    private func bildir(_ l: [VerificationResult<Transaction>]) {
        var c: [[String]] = []
        for s in l {
            guard case .verified(let t) = s, t.revocationDate == nil, t.productID.hasPrefix(Self.onEk) else { continue }
            let id = String(t.productID.dropFirst(Self.onEk.count))
            let j = String(Self.kalici.contains(id) ? t.originalID : t.id) // kalıcı ürün geri yüklenince aynı jeton
            if bekleyen[j] != nil, c.contains(where: { $0[1] == j }) { continue }
            bekleyen[j] = t
            c.append([id, j])
        }
        if !c.isEmpty { yolla("AYAZ_SATIN", c) }
    }

    private func olmadi(_ n: String) { js?("window.AYAZ_SATIN_OLMADI&&AYAZ_SATIN_OLMADI('\(n)')") }

    private func yolla(_ ad: String, _ v: [[String]]) {
        guard let d = try? JSONSerialization.data(withJSONObject: v), let s = String(data: d, encoding: .utf8) else { return }
        js?("window.\(ad)&&\(ad)(\(s))")
    }
}
