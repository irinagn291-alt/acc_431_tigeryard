import SpriteKit
import UIKit

/// Manual frame layout for the snow lane and the cabinet bars above it.
final class YardViewController: UIViewController {
    var onHop: (() -> Void)?
    var onLand: ((UUID) -> Void)?
    var onRefuse: (() -> Void)?
    var onRecords: (() -> Void)?
    var onTrails: (() -> Void)?
    var onSettings: (() -> Void)?
    var onStart: (() -> Void)?

    private let skView = SKView()
    private let scene = YardScene(size: CGSize(width: 320, height: 480))
    private let topBar = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    private let bottomBar = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    private let depthCaption = UILabel()
    private let depthLabel = UILabel()
    private let statusLabel = UILabel()
    private let bestLabel = UILabel()
    private let phaseLabel = UILabel()
    private let trailsButton = UIButton(type: .system)
    private let recordsButton = UIButton(type: .system)
    private let settingsButton = UIButton(type: .system)
    private let hopButton = UIButton(type: .system)
    private var chrome = YardChrome(
        depthText: CabinetFormat.integer(0),
        bestText: CabinetFormat.integer(0),
        phaseText: "Clear",
        dayText: "",
        status: "",
        hopTitle: "Hop",
        hopEnabled: false,
        tiles: [],
        chickenColumn: 0,
        phase: nil,
        targetID: nil,
        highlightID: nil,
        hopToken: 0,
        flakes: 1,
        primaryIsStart: true
    )
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CabinetColor.bg
        skView.presentScene(scene)
        skView.preferredFramesPerSecond = 60
        skView.ignoresSiblingOrder = true
        skView.allowsTransparency = false
        skView.backgroundColor = CabinetColor.bg
        scene.onHop = { [weak self] in
            MainActor.assumeIsolated { self?.onHop?() }
        }
        scene.onLand = { [weak self] id in
            MainActor.assumeIsolated { self?.onLand?(id) }
        }
        scene.onRefuse = { [weak self] in
            MainActor.assumeIsolated { self?.onRefuse?() }
        }
        view.addSubview(skView)
        configure(topBar)
        configure(bottomBar)
        styleCaption(depthCaption, text: "Depth")
        styleFigure(depthLabel)
        styleBody(statusLabel)
        styleCaption(bestLabel, text: "")
        styleCaption(phaseLabel, text: "")
        configureHop()
        configureRecords()
        trailsButton.setTitle(String(localized: "Trails"), for: .normal)
        trailsButton.accessibilityLabel = String(localized: "Feather trails")
        trailsButton.setTitleColor(CabinetColor.ink, for: .normal)
        trailsButton.backgroundColor = CabinetColor.surface
        trailsButton.layer.cornerRadius = Cabinet.chip
        trailsButton.addAction(UIAction { [weak self] _ in self?.onTrails?() }, for: .touchUpInside)
        bottomBar.contentView.addSubview(trailsButton)
        configureSettings()
        topBar.contentView.addSubview(depthCaption)
        topBar.contentView.addSubview(depthLabel)
        topBar.contentView.addSubview(statusLabel)
        topBar.contentView.addSubview(recordsButton)
        topBar.contentView.addSubview(settingsButton)
        bottomBar.contentView.addSubview(bestLabel)
        bottomBar.contentView.addSubview(phaseLabel)
        bottomBar.contentView.addSubview(hopButton)
        view.addSubview(topBar)
        view.addSubview(bottomBar)
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (controller: Self, _) in
            controller.applyFonts()
            controller.view.setNeedsLayout()
        }
        applyFonts()
        render()
    }

    func apply(_ chrome: YardChrome) {
        guard chrome != self.chrome else { return }
        self.chrome = chrome
        render()
        scene.apply(chrome)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutFrames()
        scene.size = skView.bounds.size
        scene.playInsets = UIEdgeInsets(
            top: topBar.frame.maxY,
            left: 0,
            bottom: view.bounds.height - bottomBar.frame.minY,
            right: 0
        )
        scene.noteLayout()
    }

    private func render() {
        depthLabel.text = chrome.depthText
        depthLabel.accessibilityLabel = String(localized: "Depth \(chrome.depthText)")
        statusLabel.text = NSLocalizedString(chrome.status, comment: "")
        bestLabel.text = String(localized: "Best \(chrome.bestText)")
        phaseLabel.text = "\(NSLocalizedString(chrome.phaseText, comment: "")) · \(chrome.dayText)"
        hopButton.setTitle(NSLocalizedString(chrome.hopTitle, comment: ""), for: .normal)
        hopButton.isEnabled = chrome.hopEnabled
        hopButton.accessibilityLabel = NSLocalizedString(chrome.hopTitle, comment: "")
        paintHop()
    }

    private func layoutFrames() {
        let safe = view.safeAreaInsets
        let width = view.bounds.width
        skView.frame = view.bounds
        applyFonts()
        let outer = Cabinet.outer
        let barWidth = width - outer * 2
        let captionHeight = depthCaption.font.lineHeight
        let figureHeight = depthLabel.font.lineHeight
        let statusHeight = max(statusLabel.font.lineHeight * 2, Cabinet.hit)
        let topHeight = Cabinet.pad + captionHeight + Cabinet.unit + figureHeight + Cabinet.unit + statusHeight + Cabinet.pad
        topBar.frame = CGRect(x: outer, y: safe.top + Cabinet.unit, width: barWidth, height: topHeight)
        let gear = Cabinet.hit
        settingsButton.frame = CGRect(
            x: barWidth - Cabinet.pad - gear,
            y: Cabinet.pad,
            width: gear,
            height: gear
        )
        let recordsWidth = max(Cabinet.hit, recordsButton.sizeThatFits(CGSize(width: 200, height: gear)).width + Cabinet.pad)
        recordsButton.frame = CGRect(
            x: settingsButton.frame.minX - Cabinet.unit - recordsWidth,
            y: Cabinet.pad,
            width: recordsWidth,
            height: gear
        )
        let textWidth = max(Cabinet.hit, recordsButton.frame.minX - Cabinet.pad * 2)
        depthCaption.frame = CGRect(x: Cabinet.pad, y: Cabinet.pad, width: textWidth, height: captionHeight)
        depthLabel.frame = CGRect(
            x: Cabinet.pad,
            y: depthCaption.frame.maxY + Cabinet.unit,
            width: textWidth,
            height: figureHeight
        )
        statusLabel.frame = CGRect(
            x: Cabinet.pad,
            y: depthLabel.frame.maxY + Cabinet.unit,
            width: barWidth - Cabinet.pad * 2,
            height: statusHeight
        )
        let metaHeight = bestLabel.font.lineHeight
        let bottomHeight = Cabinet.pad + metaHeight + Cabinet.unit + Cabinet.hit + Cabinet.pad
        bottomBar.frame = CGRect(
            x: outer,
            y: view.bounds.height - safe.bottom - Cabinet.unit - bottomHeight,
            width: barWidth,
            height: bottomHeight
        )
        bestLabel.frame = CGRect(x: Cabinet.pad, y: Cabinet.pad, width: (barWidth - Cabinet.pad * 3) * 0.45, height: metaHeight)
        phaseLabel.frame = CGRect(
            x: bestLabel.frame.maxX + Cabinet.unit,
            y: Cabinet.pad,
            width: barWidth - bestLabel.frame.maxX - Cabinet.pad - Cabinet.unit,
            height: metaHeight
        )
        let trailsWidth = max(70, trailsButton.intrinsicContentSize.width + Cabinet.pad * 2)
        trailsButton.frame = CGRect(x: Cabinet.pad, y: bestLabel.frame.maxY + Cabinet.unit, width: trailsWidth, height: Cabinet.hit)
        hopButton.frame = CGRect(
            x: trailsButton.frame.maxX + Cabinet.unit,
            y: bestLabel.frame.maxY + Cabinet.unit,
            width: barWidth - trailsButton.frame.maxX - Cabinet.unit - Cabinet.pad,
            height: Cabinet.hit
        )
        round(topBar)
        round(bottomBar)
    }

    private func applyFonts() {
        depthCaption.font = GeorgiaType.ui(13, style: .caption1)
        depthLabel.font = GeorgiaType.ui(40, style: .largeTitle)
        statusLabel.font = GeorgiaType.ui(17, style: .body)
        bestLabel.font = GeorgiaType.ui(15, style: .callout)
        phaseLabel.font = GeorgiaType.ui(15, style: .callout)
        hopButton.titleLabel?.font = GeorgiaType.ui(15, style: .callout)
        recordsButton.titleLabel?.font = GeorgiaType.ui(15, style: .callout)
    }

    private func configure(_ bar: UIVisualEffectView) {
        bar.clipsToBounds = true
    }

    private func round(_ bar: UIVisualEffectView) {
        bar.layer.cornerRadius = Cabinet.card
        bar.layer.borderWidth = Cabinet.hairline
        bar.layer.borderColor = CabinetColor.muted.withAlphaComponent(0.45).cgColor
    }

    private func styleCaption(_ label: UILabel, text: String) {
        label.text = NSLocalizedString(text, comment: "")
        label.textColor = CabinetColor.muted
        label.numberOfLines = 1
        label.adjustsFontForContentSizeCategory = true
    }

    private func styleFigure(_ label: UILabel) {
        label.textColor = CabinetColor.ink
        label.numberOfLines = 1
        label.adjustsFontForContentSizeCategory = true
        label.adjustsFontSizeToFitWidth = false
    }

    private func styleBody(_ label: UILabel) {
        label.textColor = CabinetColor.ink
        label.numberOfLines = 2
        label.adjustsFontForContentSizeCategory = true
    }

    private func configureHop() {
        hopButton.addTarget(self, action: #selector(hopTapped), for: .touchUpInside)
        watchPress(hopButton)
        hopButton.layer.cornerRadius = Cabinet.chip
        hopButton.layer.borderWidth = Cabinet.hairline
        hopButton.clipsToBounds = true
    }

    private func paintHop() {
        let enabled = hopButton.isEnabled
        hopButton.backgroundColor = enabled ? CabinetColor.accent : CabinetColor.surface
        hopButton.setTitleColor(enabled ? CabinetColor.ink : CabinetColor.muted, for: .normal)
        hopButton.setTitleColor(CabinetColor.muted, for: .disabled)
        hopButton.layer.borderColor = CabinetColor.muted.withAlphaComponent(enabled ? 0.25 : 0.55).cgColor
        hopButton.alpha = enabled ? 1 : 0.55
    }

    private func configureRecords() {
        recordsButton.setTitle(String(localized: "Records"), for: .normal)
        recordsButton.setTitleColor(CabinetColor.ink, for: .normal)
        recordsButton.backgroundColor = CabinetColor.surface
        recordsButton.layer.cornerRadius = Cabinet.chip
        recordsButton.layer.borderWidth = Cabinet.hairline
        recordsButton.layer.borderColor = CabinetColor.muted.withAlphaComponent(0.55).cgColor
        recordsButton.addTarget(self, action: #selector(recordsTapped), for: .touchUpInside)
        watchPress(recordsButton)
        recordsButton.accessibilityLabel = String(localized: "Records")
    }

    private func configureSettings() {
        let image = UIImage(systemName: "gearshape")
        settingsButton.setImage(image, for: .normal)
        settingsButton.tintColor = CabinetColor.ink
        settingsButton.backgroundColor = CabinetColor.surface
        settingsButton.layer.cornerRadius = Cabinet.chip
        settingsButton.layer.borderWidth = Cabinet.hairline
        settingsButton.layer.borderColor = CabinetColor.muted.withAlphaComponent(0.55).cgColor
        settingsButton.addTarget(self, action: #selector(settingsTapped), for: .touchUpInside)
        watchPress(settingsButton)
        settingsButton.accessibilityLabel = String(localized: "Controls")
    }

    private func watchPress(_ button: UIButton) {
        button.addTarget(self, action: #selector(pressDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(pressUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    @objc private func pressDown(_ sender: UIButton) {
        sender.alpha = 0.72
        if UIAccessibility.isReduceMotionEnabled == false {
            sender.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
        }
    }

    @objc private func pressUp(_ sender: UIButton) {
        sender.transform = .identity
        if sender === hopButton {
            paintHop()
        } else {
            sender.alpha = 1
        }
    }

    @objc private func hopTapped() {
        if chrome.primaryIsStart {
            onStart?()
        } else {
            onHop?()
        }
    }

    @objc private func recordsTapped() {
        onRecords?()
    }

    @objc private func settingsTapped() {
        onSettings?()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
}
