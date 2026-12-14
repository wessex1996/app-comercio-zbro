import SwiftUI
import WebKit
import Shared

@main
struct Comercio: App {
    var body: some Scene { WindowGroup { Access() } }
}

struct Access: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stores: [Store] = []
    @State private var active = false
    @State private var checking = false
    @State private var message = ""
    @State private var slug = ""
    @State private var intro = true
    @State private var expanded = false

    var body: some View {
        ZStack {
            if active {
                VStack {
                    Button("Salir") { active = false }
                    if !message.isEmpty { Text(message).font(.footnote) }
                    Browser(message: $message, active: $active, slug: slug)
                }
            } else {
                VStack {
                    Image("wordmark").resizable().scaledToFit().frame(height: 66)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(Color(red: 0.03, green: 0.09, blue: 0.2))
                        .accessibilityLabel("Zbrothers Dev")
                    HStack {
                        Text("Elige tu comercio").font(.title2.bold())
                        Spacer()
                        Button("Actualizar") { Task { await load(nil) } }
                    }.padding()
                    if checking { ProgressView() }
                    if !message.isEmpty { Text(message).padding(.horizontal) }
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 280))]) {
                            ForEach(stores, id: \.slug) { store in
                                Button {
                                    Task { await load(store.slug) }
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(store.name).font(.headline)
                                            Text(store.category).font(.subheadline).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right").foregroundStyle(.blue)
                                    }.padding().background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                                }.buttonStyle(.plain)
                            }
                        }.padding(.horizontal)
                    }
                }.disabled(checking).task { await load(nil) }
            }
            if intro && !reduceMotion {
                ZStack {
                    Color(red: 0.03, green: 0.09, blue: 0.2).ignoresSafeArea()
                    Image("official").resizable().scaledToFit().frame(width: 126)
                        .scaleEffect(expanded ? 1 : 0.58).rotationEffect(.degrees(expanded ? 0 : -14))
                        .opacity(expanded ? 1 : 0)
                }.task {
                    withAnimation(.easeOut(duration: 0.6)) { expanded = true }
                    try? await Task.sleep(nanoseconds: 760_000_000)
                    withAnimation(.easeOut(duration: 0.19)) { intro = false }
                }
            }
        }
    }

    @MainActor private func load(_ selected: String?) async {
        guard !checking else { return }
        checking = true
        defer { checking = false }
        let session = URLSession(configuration: .ephemeral, delegate: NoRedirect(), delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        var request = URLRequest(url: URL(string: Navigation.shared.home)!)
        if selected != nil {
            request.httpMethod = "HEAD"
            request.setValue(Navigation.shared.marker, forHTTPHeaderField: "User-Agent")
        }
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
            if let selected {
                guard http.statusCode == 204, http.value(forHTTPHeaderField: "X-Zbro-Mobile") == "1" else {
                    message = "Acceso móvil no habilitado."
                    return
                }
                slug = selected
                message = ""
                active = true
            } else {
                guard http.statusCode == 200 else { throw URLError(.badServerResponse) }
                stores = Directory.shared.parse(html: String(decoding: data, as: UTF8.self))
                message = stores.isEmpty ? "No hay comercios disponibles." : ""
            }
        } catch { message = "No se pudo conectar al servidor." }
    }
}
final class NoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

struct Browser: UIViewRepresentable {
    @Binding var message: String
    @Binding var active: Bool
    let slug: String
    func makeCoordinator() -> Delegate { Delegate(self) }
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.applicationNameForUserAgent = Navigation.shared.marker
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        #if DEBUG
        if #available(iOS 16.4, *) { web.isInspectable = true }
        #endif
        let css = MobileLayout.shared.css
        let source = """
            const mobileStyle = document.createElement('style');
            mobileStyle.textContent = \(String(data: try! JSONEncoder().encode(css), encoding: .utf8)!);
            document.head.appendChild(mobileStyle);
            """
        web.configuration.userContentController.addUserScript(WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        web.load(URLRequest(url: URL(string: Navigation.shared.home + "?negocio=" + slug)!))
        return web
    }
    func updateUIView(_ web: WKWebView, context: Context) {}
    static func dismantleUIView(_ web: WKWebView, coordinator: Delegate) {
        web.navigationDelegate = nil
        web.uiDelegate = nil
        web.stopLoading()
    }
    final class Delegate: NSObject, WKNavigationDelegate, WKUIDelegate {
        private var upgradedRedirect: URL?
        let owner: Browser
        init(_ owner: Browser) { self.owner = owner }
        func webView(_ web: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            // Payara may emit HTTP Location behind the HTTPS proxy. Only upgrade
            // same-site top-level GET navigation. Never replay form submissions.
            if let url = action.request.url, action.navigationType == .linkActivated,
               action.request.httpMethod == "GET",
               Navigation.shared.storage(url: url.absoluteString) ||
               Navigation.shared.menu(url: url.absoluteString, slug: owner.slug) {
                decisionHandler(.cancel)
                UIApplication.shared.open(url)
                return
            }
            if let url = action.request.url, url.scheme == "http" {
                decisionHandler(.cancel)
                guard action.targetFrame?.isMainFrame == true,
                      action.navigationType == .other, action.request.httpMethod == "GET",
                      url.absoluteString.hasPrefix("http://zbrothersdev.com/comercio-zbro/"),
                      let secure = URL(string: "https:" + String(url.absoluteString.dropFirst(5))),
                      secure != upgradedRedirect,
                      Navigation.shared.permitsCommerce(url: secure.absoluteString, main: true, slug: owner.slug)
                else { fail(); return }
                upgradedRedirect = secure
                web.load(URLRequest(url: secure))
                return
            }
            if let url = action.request.url, action.request.httpMethod == "GET",
               Navigation.shared.document(url: url.absoluteString) {
                if action.targetFrame == nil {
                    decisionHandler(.cancel)
                    web.load(action.request)
                } else { decisionHandler(.allow) }
                return
            }
            guard let frame = action.targetFrame, let url = action.request.url,
                  action.navigationType != .formResubmitted,
                  Navigation.shared.permitsCommerce(url: url.absoluteString, main: frame.isMainFrame, slug: owner.slug) else {
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
        func webView(_ web: WKWebView, decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if response.isForMainFrame { upgradedRedirect = nil }
            guard let http = response.response as? HTTPURLResponse, let url = http.url,
                  http.statusCode < 400, response.canShowMIMEType,
                  Navigation.shared.permitsCommerce(url: url.absoluteString, main: response.isForMainFrame, slug: owner.slug)
                    || (Navigation.shared.document(url: url.absoluteString) && http.mimeType == "application/pdf") else {
                decisionHandler(.cancel)
                if response.isForMainFrame { fail() }
                return
            }
            decisionHandler(.allow)
        }
        private func show(_ web: WKWebView, _ alert: UIAlertController) -> Bool {
            guard let root = web.window?.rootViewController, root.presentedViewController == nil else { return false }
            root.present(alert, animated: true)
            return true
        }
        func webView(_ web: WKWebView, runJavaScriptAlertPanelWithMessage text: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            let alert = UIAlertController(title: "Comercio ZBRO", message: text, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in completionHandler() })
            if !frame.isMainFrame || !show(web, alert) { completionHandler() }
        }
        func webView(_ web: WKWebView, runJavaScriptConfirmPanelWithMessage text: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            let alert = UIAlertController(title: "Comercio ZBRO", message: text, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in completionHandler(true) })
            if !frame.isMainFrame || !show(web, alert) { completionHandler(false) }
        }
        func fail() {
            owner.message = "Conexión interrumpida. Verifica la operación antes de repetirla."

        }
        func webView(_ web: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled { fail() }
        }
    }
}
