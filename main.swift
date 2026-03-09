import Cocoa
import QuartzCore

// MARK: - Configuration

struct RippleConfig {
    enum ColorOption: String, CaseIterable {
        case blue, red, green, purple, orange, pink, white

        var color: NSColor {
            switch self {
            case .blue: return .systemBlue
            case .red: return .systemRed
            case .green: return .systemGreen
            case .purple: return .systemPurple
            case .orange: return .systemOrange
            case .pink: return .systemPink
            case .white: return .white
            }
        }

        var title: String { rawValue.capitalized }
    }

    enum SizeOption: String, CaseIterable {
        case small, medium, large

        var radius: CGFloat {
            switch self {
            case .small: return 18
            case .medium: return 28
            case .large: return 42
            }
        }

        var title: String { rawValue.capitalized }
    }
}

// MARK: - Ripple Animation View

class RippleView: NSView {
    private let rippleColor: NSColor
    private let rippleRadius: CGFloat

    init(viewSize: CGFloat, color: NSColor, radius: CGFloat) {
        self.rippleColor = color
        self.rippleRadius = radius
        super.init(frame: NSRect(x: 0, y: 0, width: viewSize, height: viewSize))
        wantsLayer = true
    }

    required init?(coder: NSCoder) { fatalError() }

    func playAnimation(completion: @escaping () -> Void) {
        guard let rootLayer = self.layer else { completion(); return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let d = rippleRadius * 2

        // Inner filled circle — appears then fades
        let fill = CALayer()
        fill.bounds = CGRect(x: 0, y: 0, width: d, height: d)
        fill.position = center
        fill.cornerRadius = rippleRadius
        fill.backgroundColor = rippleColor.withAlphaComponent(0.2).cgColor
        fill.borderWidth = 2.0
        fill.borderColor = rippleColor.withAlphaComponent(0.5).cgColor
        rootLayer.addSublayer(fill)

        // Outer expanding ring
        let ring = CALayer()
        ring.bounds = CGRect(x: 0, y: 0, width: d, height: d)
        ring.position = center
        ring.cornerRadius = rippleRadius
        ring.borderWidth = 2.0
        ring.borderColor = rippleColor.withAlphaComponent(0.7).cgColor
        ring.backgroundColor = NSColor.clear.cgColor
        rootLayer.addSublayer(ring)

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        // Fill: fade out
        let fillAnim = CABasicAnimation(keyPath: "opacity")
        fillAnim.fromValue = 1.0
        fillAnim.toValue = 0.0
        fillAnim.duration = 0.35
        fillAnim.timingFunction = CAMediaTimingFunction(name: .easeOut)
        fillAnim.fillMode = .forwards
        fillAnim.isRemovedOnCompletion = false
        fill.add(fillAnim, forKey: nil)

        // Ring: scale up + fade out
        let scaleAnim = CABasicAnimation(keyPath: "transform.scale")
        scaleAnim.fromValue = 1.0
        scaleAnim.toValue = 2.8

        let fadeAnim = CABasicAnimation(keyPath: "opacity")
        fadeAnim.fromValue = 0.8
        fadeAnim.toValue = 0.0

        let group = CAAnimationGroup()
        group.animations = [scaleAnim, fadeAnim]
        group.duration = 0.5
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        group.fillMode = .forwards
        group.isRemovedOnCompletion = false
        ring.add(group, forKey: nil)

        CATransaction.commit()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            completion()
        }
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var globalMonitor: Any?
    private var activeWindows: [NSWindow] = []
    private let defaults = UserDefaults.standard

    // MARK: Persisted settings

    private var isEnabled: Bool {
        get { defaults.object(forKey: "enabled") == nil ? true : defaults.bool(forKey: "enabled") }
        set { defaults.set(newValue, forKey: "enabled") }
    }

    private var selectedColor: RippleConfig.ColorOption {
        get { RippleConfig.ColorOption(rawValue: defaults.string(forKey: "color") ?? "") ?? .blue }
        set { defaults.set(newValue.rawValue, forKey: "color") }
    }

    private var selectedSize: RippleConfig.SizeOption {
        get { RippleConfig.SizeOption(rawValue: defaults.string(forKey: "size") ?? "") ?? .medium }
        set { defaults.set(newValue.rawValue, forKey: "size") }
    }

    private var rightClickEnabled: Bool {
        get { defaults.bool(forKey: "rightClick") }
        set { defaults.set(newValue, forKey: "rightClick") }
    }

    // MARK: Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        if isEnabled { startMonitoring() }
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopMonitoring()
    }

    // MARK: Status bar

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        updateStatusIcon()
        statusItem.menu = buildMenu()
    }

    private func updateStatusIcon() {
        guard let button = statusItem.button else { return }
        let name = isEnabled ? "target" : "circle.dashed"
        let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        button.image = NSImage(systemSymbolName: name, accessibilityDescription: "ClickRipple")?
            .withSymbolConfiguration(config)
        button.appearsDisabled = !isEnabled
    }

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()

        // Enable / Disable
        let toggle = NSMenuItem(title: isEnabled ? "Enabled" : "Disabled",
                                action: #selector(toggleEnabled), keyEquivalent: "e")
        toggle.target = self
        toggle.state = isEnabled ? .on : .off
        menu.addItem(toggle)

        menu.addItem(.separator())

        // Color submenu
        let colorItem = NSMenuItem(title: "Color", action: nil, keyEquivalent: "")
        let colorMenu = NSMenu()
        for option in RippleConfig.ColorOption.allCases {
            let item = NSMenuItem(title: option.title, action: #selector(selectColor(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = option
            item.state = option == selectedColor ? .on : .off
            colorMenu.addItem(item)
        }
        colorItem.submenu = colorMenu
        menu.addItem(colorItem)

        // Size submenu
        let sizeItem = NSMenuItem(title: "Size", action: nil, keyEquivalent: "")
        let sizeMenu = NSMenu()
        for option in RippleConfig.SizeOption.allCases {
            let item = NSMenuItem(title: option.title, action: #selector(selectSize(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = option
            item.state = option == selectedSize ? .on : .off
            sizeMenu.addItem(item)
        }
        sizeItem.submenu = sizeMenu
        menu.addItem(sizeItem)

        // Right click toggle
        let rc = NSMenuItem(title: "Right Click", action: #selector(toggleRightClick), keyEquivalent: "")
        rc.target = self
        rc.state = rightClickEnabled ? .on : .off
        menu.addItem(rc)

        menu.addItem(.separator())

        menu.addItem(NSMenuItem(title: "Quit ClickRipple",
                                action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        return menu
    }

    // MARK: Event monitoring

    private func startMonitoring() {
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) {
            [weak self] event in
            guard let self = self, self.isEnabled else { return }
            if event.type == .rightMouseDown && !self.rightClickEnabled { return }
            self.showRipple(at: NSEvent.mouseLocation)
        }
    }

    private func stopMonitoring() {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
    }

    // MARK: Ripple display

    private func showRipple(at point: NSPoint) {
        let radius = selectedSize.radius
        let viewSize = radius * 6

        let window = NSWindow(
            contentRect: NSRect(x: point.x - viewSize / 2,
                                y: point.y - viewSize / 2,
                                width: viewSize, height: viewSize),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .screenSaver
        window.ignoresMouseEvents = true
        window.hasShadow = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]

        let rippleView = RippleView(viewSize: viewSize, color: selectedColor.color, radius: radius)
        window.contentView = rippleView
        window.orderFrontRegardless()

        activeWindows.append(window)

        rippleView.playAnimation { [weak self] in
            window.orderOut(nil)
            self?.activeWindows.removeAll { $0 === window }
        }
    }

    // MARK: Actions

    @objc private func toggleEnabled() {
        isEnabled.toggle()
        if isEnabled { startMonitoring() } else { stopMonitoring() }
        updateStatusIcon()
        statusItem.menu = buildMenu()
    }

    @objc private func selectColor(_ sender: NSMenuItem) {
        guard let option = sender.representedObject as? RippleConfig.ColorOption else { return }
        selectedColor = option
        statusItem.menu = buildMenu()
    }

    @objc private func selectSize(_ sender: NSMenuItem) {
        guard let option = sender.representedObject as? RippleConfig.SizeOption else { return }
        selectedSize = option
        statusItem.menu = buildMenu()
    }

    @objc private func toggleRightClick() {
        rightClickEnabled.toggle()
        statusItem.menu = buildMenu()
    }
}

// MARK: - Main

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
