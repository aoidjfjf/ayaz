import UIKit
import WebKit

/// AYAZ: oyun dosyaları uygulamanın içinde durur, internet olmadan çalışır.
final class OyunEkrani: UIViewController, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
    static let gece = UIColor(red: 5 / 255, green: 7 / 255, blue: 11 / 255, alpha: 1)
    // Kayıtlar (para, elmas, arabalar) bu adrese bağlı saklanır: DEĞİŞTİRME, yoksa oyuncular kaydını kaybeder
    static let sema = "ayaz"
    private static let giris = URL(string: "ayaz://oyun/index.html")!

    private var web: WKWebView!
    private let egim = Egim()
    private let reklam = Reklam()
    private let satis = Satis()

    override func loadView() {
        view = UIView()
        view.backgroundColor = Self.gece
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        egim.veri = { [weak self] a in self?.js("window.__egim&&__egim(\(a))") }
        reklam.hazirlik = { [weak self] v in self?.js("window.__rek&&__rek(\(v))") }
        reklam.bitti = { [weak self] odul in self?.js("window.__rekSon&&__rekSon(\(odul))") }
        reklam.araHazirlik = { [weak self] v in self?.js("window.__ara&&__ara(\(v))") }
        satis.js = { [weak self] k in self?.js(k) }
        satis.basla()
        kur()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reklam.baslat(self)
    }

    private func kur() {
        let c = WKWebViewConfiguration()
        c.setURLSchemeHandler(Dosyalar(), forURLScheme: Self.sema)
        c.allowsInlineMediaPlayback = true
        c.mediaTypesRequiringUserActionForPlayback = []
        c.dataDetectorTypes = []
        let u = WKUserContentController()
        u.add(Zayif(self), name: "ayaz")
        u.addUserScript(WKUserScript(source: Self.kopru(Kayit.oku()), injectionTime: .atDocumentStart, forMainFrameOnly: true))
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-surus") { u.addUserScript(WKUserScript(source: Self.denemeSurusu, injectionTime: .atDocumentStart, forMainFrameOnly: true)) }
        #endif
        c.userContentController = u

        let w = WKWebView(frame: view.bounds, configuration: c)
        w.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        w.navigationDelegate = self
        w.uiDelegate = self
        w.isOpaque = false
        w.backgroundColor = Self.gece
        w.allowsLinkPreview = false
        w.allowsBackForwardNavigationGestures = false
        w.scrollView.isScrollEnabled = false
        w.scrollView.bounces = false
        w.scrollView.contentInsetAdjustmentBehavior = .never
        #if DEBUG
        if #available(iOS 16.4, *) { w.isInspectable = true }
        #endif
        view.addSubview(w)
        web = w
        w.load(URLRequest(url: Self.giris))
    }

    private func js(_ k: String) { web?.evaluateJavaScript(k, completionHandler: nil) }

    func gorunur(_ v: Bool) {
        egim.gorunur(v)
        if !v { js("window.__yedekle&&__yedekle()") }
    }

    /// Oyunun Android sürümüyle aynı komutları görmesini sağlar: AyazReklam, AyazEgim. Kayıt silinmişse yedekten geri koyar.
    private static func kopru(_ yedek: String?) -> String {
        let y = yedek.flatMap { try? JSONSerialization.data(withJSONObject: [$0]) }.flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
        return """
        (() => {
          const yolla = (k, v) => { try { webkit.messageHandlers.ayaz.postMessage({ k, v: v ?? null }); } catch (e) {} };
          let hazir = false, araVar = false, acik = false, aci = 999;
          window.AYAZ_APPLE = 1; /* mağaza yazıları App Store'a göre */
          const odak = document.hasFocus.bind(document);
          document.hasFocus = () => !acik && odak(); /* reklam ekrandayken oyun "takıldı" sanıp ödülü iptal etmesin */
          window.AyazReklam = { hazir() { if (!hazir) yolla('yukle'); return hazir; }, goster() { acik = true; yolla('goster'); }, araHazir() { if (!araVar) yolla('arayukle'); return araVar; }, ara() { acik = true; yolla('ara'); } };
          window.__ara = v => { araVar = !!v; };
          window.AyazMagaza = { al(id) { yolla('al', String(id)); }, teslim(id, jeton) { yolla('teslim', String(jeton)); }, yenile() { yolla('yenile'); }, geriYukle() { yolla('geri'); } };
          window.__rek = v => { hazir = !!v; if (window.AYAZ_REKLAM_HAZIR) AYAZ_REKLAM_HAZIR(hazir); };
          window.__rekSon = v => { acik = false; if (window.AYAZ_REKLAM) AYAZ_REKLAM(!!v); };
          window.AyazEgim = { ac() { yolla('egim', 1); }, kapa() { aci = 999; yolla('egim', 0); }, aci() { return aci; } };
          window.__egim = v => { aci = v; };
          try {
            const y = \(y)[0];
            if (y && !localStorage.getItem('ayaz.kayit')) { const o = JSON.parse(y); for (const k in o) if (k.startsWith('ayaz')) localStorage.setItem(k, o[k]); }
            localStorage.setItem('ayaz.ios', '1'); /* "ana ekrana ekle" ipucu uygulamada gereksiz */
          } catch (e) {}
          let son = '';
          window.__yedekle = () => { try { if (!localStorage.getItem('ayaz.kayit')) return; const o = {}; for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (k.startsWith('ayaz')) o[k] = localStorage.getItem(k); } const s = JSON.stringify(o); if (s !== son) { son = s; yolla('yedek', s); } } catch (e) {} };
          setInterval(__yedekle, 20000); addEventListener('visibilitychange', () => { if (document.hidden) __yedekle(); });
          addEventListener('contextmenu', e => e.preventDefault());
        })();
        """
    }

    func userContentController(_ u: WKUserContentController, didReceive m: WKScriptMessage) {
        guard m.frameInfo.isMainFrame, let d = m.body as? [String: Any], let k = d["k"] as? String else { return }
        switch k {
        case "yukle": reklam.yukle()
        case "goster": reklam.goster(self)
        case "arayukle": reklam.araYukle()
        case "ara": reklam.araGoster(self)
        case "al": if let s = d["v"] as? String { satis.al(s, view.window?.windowScene) }
        case "teslim": if let s = d["v"] as? String { satis.teslim(s) }
        case "yenile": satis.yenile()
        case "geri": satis.geriYukle()
        case "egim": egim.istek((d["v"] as? NSNumber)?.boolValue ?? false, yon: { [weak self] in self?.view.window?.windowScene?.interfaceOrientation ?? .landscapeRight })
        case "yedek": if let s = d["v"] as? String { Kayit.yaz(s) }
        #if DEBUG
        case "log": print("OYUN", d["v"] ?? "")
        #endif
        default: break
        }
    }

    #if DEBUG
    /// Derleme denemesi: sürüşü kendi başlatır, hataları ve kare hızını yazar. Mağaza sürümünde yoktur.
    private static let denemeSurusu = """
    (() => {
      const L = t => webkit.messageHandlers.ayaz.postMessage({ k: 'log', v: String(t).slice(0, 500) }), $ = i => document.getElementById(i);
      addEventListener('error', e => L('HATA ' + (e.message || e.target?.src)), true); addEventListener('unhandledrejection', e => L('HATA söz ' + e.reason));
      for (const k of ['error', 'warn']) { const o = console[k]; console[k] = (...a) => { L(k + ' ' + a.join(' ')); o.apply(console, a); }; }
      let kare = 0; const say = () => { kare++; requestAnimationFrame(say); }; requestAnimationFrame(say);
      let s = 0; const t = setInterval(() => { s += 5; const e = $('ui')?.dataset.e; L(`${s} sn ekran=${e} yük=${!!$('load')} kare/sn=${(kare / 5).toFixed(1)}`); kare = 0;
        if ($('load')) return; if ($('hdy') && !$('hdy').hidden) return document.querySelector('[data-kap]').click();
        if (e === 'ana') return $('play').click(); if (e !== 'sur' && $('go') && !$('go').disabled) return $('go').click(); if (s > 300) clearInterval(t); }, 5000);
    })();
    """
    #endif

    // Oyun dışındaki bağlantılar tarayıcıda açılır
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let u = a.request.url, u.scheme != Self.sema, u.scheme != "about", u.scheme != "blob" else { decisionHandler(.allow); return }
        decisionHandler(.cancel)
        if u.scheme == "https" || u.scheme == "mailto" { UIApplication.shared.open(u) }
    }

    func webView(_ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = a.request.url, u.scheme == "https" { UIApplication.shared.open(u) }
        return nil
    }

    // Bellek bitip çizim işlemi kapanırsa uygulama siyah kalmasın, oyun yeniden açılsın
    func webViewWebContentProcessDidTerminate(_ w: WKWebView) {
        egim.istek(false, yon: { .landscapeRight })
        w.load(URLRequest(url: Self.giris))
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { false }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all } // yanlışlıkla kaydırınca oyundan çıkılmasın
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
}

/// Oyun dosyalarını uygulamanın içinden verir
private final class Dosyalar: NSObject, WKURLSchemeHandler {
    private let kok = Bundle.main.bundleURL.appendingPathComponent("oyun", isDirectory: true).standardizedFileURL
    private let is_ = DispatchQueue(label: "ayaz.dosya", qos: .userInitiated)
    private var acik = Set<ObjectIdentifier>()

    func webView(_ w: WKWebView, start t: WKURLSchemeTask) {
        guard let u = t.request.url else { t.didFailWithError(URLError(.badURL)); return }
        let id = ObjectIdentifier(t)
        acik.insert(id)
        let p = u.path.isEmpty || u.path == "/" ? "/index.html" : u.path
        let f = kok.appendingPathComponent(String(p.dropFirst())).standardizedFileURL
        let icerde = f.path.hasPrefix(kok.path + "/")
        is_.async { [weak self] in
            let d = icerde ? try? Data(contentsOf: f, options: .mappedIfSafe) : nil
            DispatchQueue.main.async {
                guard let self, self.acik.remove(id) != nil else { return } // sayfa isteği iptal ettiyse dokunma
                let b = ["Content-Type": Self.tur(f.pathExtension), "Content-Length": String(d?.count ?? 0), "Cache-Control": "no-store"]
                t.didReceive(HTTPURLResponse(url: u, statusCode: d == nil ? 404 : 200, httpVersion: "HTTP/1.1", headerFields: b)!)
                t.didReceive(d ?? Data())
                t.didFinish()
            }
        }
    }

    func webView(_ w: WKWebView, stop t: WKURLSchemeTask) { acik.remove(ObjectIdentifier(t)) }

    private static func tur(_ e: String) -> String {
        switch e {
        case "html": return "text/html; charset=utf-8"
        case "js": return "text/javascript; charset=utf-8"
        case "txt": return "text/plain; charset=utf-8"
        case "webp": return "image/webp"
        case "png": return "image/png"
        case "glb": return "model/gltf-binary"
        default: return "application/octet-stream"
        }
    }
}

/// WKUserContentController kendisine verileni bırakmaz; ekranı bellekte tutmasın diye araya girer
private final class Zayif: NSObject, WKScriptMessageHandler {
    private weak var h: WKScriptMessageHandler?
    init(_ h: WKScriptMessageHandler) { self.h = h }
    func userContentController(_ u: WKUserContentController, didReceive m: WKScriptMessage) { h?.userContentController(u, didReceive: m) }
}

/// Oyun kaydının ikinci kopyası: iCloud yedeğine de girer
private enum Kayit {
    private static var dosya: URL? {
        guard let d = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true) else { return nil }
        return d.appendingPathComponent("ayaz-kayit.json")
    }
    static func oku() -> String? { dosya.flatMap { try? String(contentsOf: $0, encoding: .utf8) } }
    static func yaz(_ s: String) { if s.utf8.count < 2_000_000, let f = dosya { try? s.write(to: f, atomically: true, encoding: .utf8) } }
}
