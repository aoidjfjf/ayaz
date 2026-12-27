import CoreMotion
import UIKit

/// Telefonu yatırarak direksiyon: yerçekiminin ekranın yatay eksenine düşen payını dereceye çevirir. Sağ yan aşağı inince artı.
final class Egim {
    var veri: ((Double) -> Void)?
    private let m = CMMotionManager()
    private var istendi = false, gorunuyor = true, acik = false
    private var son: Double?
    private var yon: () -> UIInterfaceOrientation = { .landscapeRight }

    func istek(_ v: Bool, yon: @escaping () -> UIInterfaceOrientation) { istendi = v; self.yon = yon; guncelle() }
    func gorunur(_ v: Bool) { gorunuyor = v; guncelle() }

    private func guncelle() {
        let g = istendi && gorunuyor && m.isDeviceMotionAvailable
        if g == acik { return }
        acik = g
        guard g else { m.stopDeviceMotionUpdates(); son = nil; veri?(999); return }
        m.deviceMotionUpdateInterval = 1.0 / 60
        m.startDeviceMotionUpdates(to: .main) { [weak self] d, _ in
            guard let self, self.acik, let g = d?.gravity else { return }
            let y = Self.aci(g.x, g.y, g.z, self.yon())
            let a = self.son.map { $0 + (y - $0) * 0.4 } ?? y
            self.son = a
            self.veri?((a * 100).rounded() / 100)
        }
    }

    /// iOS'ta gravity aşağıyı gösterir: dik tutunca y = -1. Ekranın sağ kenarına düşen pay ne kadar büyükse sağ o kadar aşağıdadır.
    static func aci(_ x: Double, _ y: Double, _ z: Double, _ yon: UIInterfaceOrientation) -> Double {
        let sag: Double
        switch yon {
        case .landscapeRight: sag = -y      // ana ekran çizgisi sağda: telefonun altı ekranın sağıdır
        case .landscapeLeft: sag = y        // telefonun üstü ekranın sağıdır
        case .portraitUpsideDown: sag = -x
        default: sag = x
        }
        let k = (x * x + y * y + z * z).squareRoot()
        return k < 0.1 ? 0 : asin(max(-1, min(1, sag / k))) * 180 / .pi
    }
}
