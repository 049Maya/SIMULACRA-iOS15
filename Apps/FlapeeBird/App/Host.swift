import SpriteKit
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: nil, sessionRole: session.role)
        config.delegateClass = WindowDelegate.self
        return config
    }
}

class WindowDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    let root = Monitor()
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let screen = scene as? UIWindowScene else { return }
        window = UIWindow(windowScene: screen)
        window?.rootViewController = root
        window?.makeKeyAndVisible()
    }
    func sceneDidBecomeActive(_ scene: UIScene) { root.run(true) }
    func sceneWillResignActive(_ scene: UIScene) { root.run(false) }
    func sceneDidEnterBackground(_ scene: UIScene) { root.run(false) }
}

final class Monitor: UIViewController {
    let canvas = SKView()
    #if DEBUG
    private let bar = UIStackView()
    private weak var toggle: UIButton?
    #endif
    let movement = Movement(size: CGSize(width: 1, height: 1))
    #if DEBUG
    let chart = Chart(size: CGSize(width: 1, height: 1))
    #endif
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersStatusBarHidden: Bool { true }

    override func loadView() {
        view = canvas
        #if DEBUG
        chart.scaleMode = .resizeFill
        #endif
        movement.scaleMode = .resizeFill
        canvas.presentScene(movement)
        #if DEBUG
        bar.isHidden = true
        let hold = UILongPressGestureRecognizer(target: self, action: #selector(diagnostics(_:)))
        hold.minimumPressDuration = 0.8
        canvas.addGestureRecognizer(hold)
        bar.spacing = 12
        bar.translatesAutoresizingMaskIntoConstraints = false
        canvas.addSubview(bar)
        NSLayoutConstraint.activate([bar.centerXAnchor.constraint(equalTo: canvas.centerXAnchor),
            bar.bottomAnchor.constraint(equalTo: canvas.safeAreaLayoutGuide.bottomAnchor, constant: -6)])
        func button(_ title: String, _ action: @escaping (UIAction) -> Void) -> UIButton {
            let b = UIButton(configuration: .filled(), primaryAction: UIAction(title: title, handler: action))
            b.heightAnchor.constraint(equalToConstant: 44).isActive = true
            bar.addArrangedSubview(b)
            return b
        }
        let reset = button("Reset") { [weak self] _ in self?.movement.reset() }
        toggle = button("Stage 1") { [weak self] _ in
            guard let self else { return }
            let show = self.canvas.scene === self.movement
            reset.isHidden = show
            let title = show ? "Play" : "Stage 1"
            self.toggle?.accessibilityLabel = title
            self.toggle?.configuration?.title = title
            self.canvas.presentScene(show ? self.chart : self.movement)
            self.run(true)
            self.view.setNeedsLayout()
        }
        #endif
        run(false)
    }
    #if DEBUG
    @objc private func diagnostics(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began, canvas.scene === movement, movement.menu else { return }
        bar.isHidden.toggle()
        movement.telemetry = !bar.isHidden
    }
    #endif

    func run(_ active: Bool) {
        #if DEBUG
        chart.resetClock()
        #endif
        movement.running = active && canvas.scene === movement
        canvas.isPaused = !active
        #if DEBUG
        NSLog("Monitor paused %d", canvas.isPaused ? 1 : 0)
        #endif
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let screen = canvas.window?.screen, canvas.bounds.width > 0 else { return }
        canvas.preferredFramesPerSecond = screen.maximumFramesPerSecond
        movement.layout(canvas.bounds.size, canvas.safeAreaInsets)
        #if DEBUG
        chart.layout(canvas.bounds.size, canvas.safeAreaInsets, screen)
        #endif
    }
    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        view.setNeedsLayout()
    }
}
