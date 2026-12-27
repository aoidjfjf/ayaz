import StoreKitTest
import XCTest
@testable import AYAZ

/// Oyunun satın alma köprüsü, sahte App Store ile uçtan uca
@MainActor
final class SatisTest: XCTestCase {
    private var magaza: SKTestSession!
    private var k: [String] = []

    override func setUp() async throws {
        magaza = try SKTestSession(configurationFileNamed: "Magaza")
        magaza.resetToDefaultState()
        magaza.disableDialogs = true
        magaza.clearTransactions()
        k = []
    }

    private func yeni() -> Satis { let s = Satis(); s.js = { [unowned self] in k.append($0) }; return s }

    private func bekle(_ parca: String, _ sn: Double = 15) async -> String? {
        for _ in 0..<Int(sn * 10) {
            if let x = k.last(where: { $0.contains(parca) }) { return x }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        return nil
    }
    private func jeton(_ s: String?) -> String { s.map { String($0.split(separator: "\"").dropLast().last ?? "") } ?? "" }

    func test1Fiyatlar() async {
        let s = yeni(); s.yenile()
        let f = await bekle("AYAZ_MAGAZA_FIYAT") ?? ""
        print("SONUC fiyat", f)
        for u in Satis.urunler { XCTAssertTrue(f.contains(u), u) }
    }

    func test2AlTeslimEt() async {
        let s = yeni(); s.al("nakit_1", nil)
        let x = await bekle("AYAZ_SATIN("); print("SONUC al", x ?? "yok")
        XCTAssertTrue(x?.contains("nakit_1") ?? false)
        s.teslim(jeton(x)); try? await Task.sleep(nanoseconds: 1_500_000_000)
        k = []; yeni().yenile()
        let y = await bekle("AYAZ_SATIN(", 4); print("SONUC teslimden sonra", y ?? "yok (doğru)")
        XCTAssertNil(y) // teslim edilen para bir daha verilmez
    }

    func test3YaridaKalan() async {
        yeni().al("elmas_2", nil)
        let x = await bekle("AYAZ_SATIN("); XCTAssertNotNil(x)
        k = []; yeni().yenile() // oyun teslim edemeden kapandı, yeniden açıldı
        let y = await bekle("AYAZ_SATIN("); print("SONUC yarıda kalan", y ?? "yok")
        XCTAssertEqual(jeton(x), jeton(y))
    }

    func test4KaliciPaket() async {
        let s = yeni(); s.al("vip_ikili", nil)
        let x = await bekle("AYAZ_SATIN("); s.teslim(jeton(x)); try? await Task.sleep(nanoseconds: 1_500_000_000)
        k = []; yeni().yenile()
        let y = await bekle("AYAZ_SATIN("); print("SONUC kalıcı paket", y ?? "yok")
        XCTAssertTrue(y?.contains("vip_ikili") ?? false)
        XCTAssertEqual(jeton(x), jeton(y))
    }

    func test5OnayBekleyen() async throws {
        magaza.askToBuyEnabled = true
        yeni().al("nakit_2", nil)
        let x = await bekle("AYAZ_SATIN_OLMADI("); print("SONUC onay", x ?? "yok")
        XCTAssertTrue(x?.contains("bekliyor") ?? false)
        magaza.askToBuyEnabled = false
    }
}
