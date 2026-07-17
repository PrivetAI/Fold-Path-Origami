import SwiftUI

@main
struct FoldPathOrigamiApp: App {
    @State private var foldPathLinkReady: Bool? = nil
    private let foldPathSourceLink = "https://foldpathorigami.org"
    private let foldPathCheckDomain = "foldpathorigami.org/privacy-policy"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = foldPathLinkReady {
                    if ready {
                        // Fullscreen WebView - the FRAME respects the top safe area
                        // (notch), only the bottom is extended.
                        FoldPathWebPanel(urlString: foldPathSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else {
                        RootView()
                            .preferredColorScheme(.light)
                    }
                } else {
                    FoldPathLoadingScreen()
                        .preferredColorScheme(.light)
                        .onAppear { checkFoldPathLink() }
                }
            }
        }
    }

    private func checkFoldPathLink() {
        guard let url = URL(string: foldPathSourceLink) else {
            foldPathLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = FoldPathRedirectTracker(checkDomain: foldPathCheckDomain)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckDomain {
                    foldPathLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(self.foldPathCheckDomain) {
                    foldPathLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(self.foldPathCheckDomain) {
                    foldPathLinkReady = false; return
                }
                if error != nil {
                    foldPathLinkReady = false; return
                }
                foldPathLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if foldPathLinkReady == nil { foldPathLinkReady = false }
        }
    }
}

final class FoldPathRedirectTracker: NSObject, URLSessionTaskDelegate {
    var resolvedURL: URL?
    var foundCheckDomain = false
    private let checkDomain: String

    init(checkDomain: String) { self.checkDomain = checkDomain }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let url = request.url?.absoluteString, url.contains(checkDomain) {
            foundCheckDomain = true
        }
        resolvedURL = request.url
        completionHandler(request) // never stop the chain
    }
}
