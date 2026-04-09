import UIKit

// MARK: - Custom Stylized Modal Base
/// Replaces system alerts with a designed, themed modal overlay
class ArcaneModalOverlay: UIView {

    // MARK: - Components
    private let backdropView = UIView()
    private let contentPanel = UIView()
    private let titleLabel = UILabel()
    private var actionStackView = UIStackView()
    private var contentStackView = UIStackView()

    // MARK: - Configuration
    private let panelWidth: CGFloat

    // MARK: - Initialization
    init(title: String, panelWidthRatio: CGFloat = 0.82) {
        self.panelWidth = ProportionAnchorKit.viewportExtent.width * panelWidthRatio
        super.init(frame: UIScreen.main.bounds)

        setupBackdrop()
        setupContentPanel()
        setupTitleLabel(title)
        setupStackViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    // MARK: - Setup
    private func setupBackdrop() {
        backdropView.frame = bounds
        backdropView.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        backdropView.alpha = 0
        addSubview(backdropView)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backdropTapped))
        backdropView.addGestureRecognizer(tapGesture)
    }

    private func setupContentPanel() {
        contentPanel.backgroundColor = SpectrumPalette.panelSubstrate
        contentPanel.layer.cornerRadius = ProportionAnchorKit.adaptiveUnit(20)
        contentPanel.layer.borderWidth = 1.5
        contentPanel.layer.borderColor = SpectrumPalette.panelBorderGlow.cgColor
        contentPanel.layer.shadowColor = SpectrumPalette.stellarAmethyst.cgColor
        contentPanel.layer.shadowOffset = CGSize(width: 0, height: 6)
        contentPanel.layer.shadowRadius = 20
        contentPanel.layer.shadowOpacity = 0.4
        contentPanel.clipsToBounds = false
        contentPanel.translatesAutoresizingMaskIntoConstraints = false
        contentPanel.alpha = 0
        contentPanel.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        addSubview(contentPanel)

        NSLayoutConstraint.activate([
            contentPanel.centerXAnchor.constraint(equalTo: centerXAnchor),
            contentPanel.centerYAnchor.constraint(equalTo: centerYAnchor),
            contentPanel.widthAnchor.constraint(equalToConstant: panelWidth)
        ])
    }

    private func setupTitleLabel(_ title: String) {
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(22), weight: .bold)
        titleLabel.textColor = SpectrumPalette.luminousText
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentPanel.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentPanel.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: contentPanel.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentPanel.trailingAnchor, constant: -20)
        ])
    }

    private func setupStackViews() {
        contentStackView.axis = .vertical
        contentStackView.spacing = 12
        contentStackView.alignment = .fill
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        contentPanel.addSubview(contentStackView)

        actionStackView.axis = .vertical
        actionStackView.spacing = 10
        actionStackView.alignment = .fill
        actionStackView.translatesAutoresizingMaskIntoConstraints = false
        contentPanel.addSubview(actionStackView)

        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            contentStackView.leadingAnchor.constraint(equalTo: contentPanel.leadingAnchor, constant: 20),
            contentStackView.trailingAnchor.constraint(equalTo: contentPanel.trailingAnchor, constant: -20),

            actionStackView.topAnchor.constraint(equalTo: contentStackView.bottomAnchor, constant: 24),
            actionStackView.leadingAnchor.constraint(equalTo: contentPanel.leadingAnchor, constant: 20),
            actionStackView.trailingAnchor.constraint(equalTo: contentPanel.trailingAnchor, constant: -20),
            actionStackView.bottomAnchor.constraint(equalTo: contentPanel.bottomAnchor, constant: -24)
        ])
    }

    // MARK: - Content Builders
    func appendContentLabel(text: String, fontSize: CGFloat = 16, color: UIColor = SpectrumPalette.fadedText,
                             alignment: NSTextAlignment = .center) {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(fontSize), weight: .regular)
        label.textColor = color
        label.textAlignment = alignment
        label.numberOfLines = 0
        contentStackView.addArrangedSubview(label)
    }

    func appendInfoRow(label: String, value: String, valueColor: UIColor = SpectrumPalette.accentText) {
        let rowView = UIView()
        rowView.translatesAutoresizingMaskIntoConstraints = false
        rowView.heightAnchor.constraint(equalToConstant: 30).isActive = true

        let labelView = UILabel()
        labelView.text = label
        labelView.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(14), weight: .medium)
        labelView.textColor = SpectrumPalette.fadedText
        labelView.translatesAutoresizingMaskIntoConstraints = false

        let valueView = UILabel()
        valueView.text = value
        valueView.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(16), weight: .bold)
        valueView.textColor = valueColor
        valueView.textAlignment = .right
        valueView.translatesAutoresizingMaskIntoConstraints = false

        rowView.addSubview(labelView)
        rowView.addSubview(valueView)

        NSLayoutConstraint.activate([
            labelView.leadingAnchor.constraint(equalTo: rowView.leadingAnchor),
            labelView.centerYAnchor.constraint(equalTo: rowView.centerYAnchor),
            valueView.trailingAnchor.constraint(equalTo: rowView.trailingAnchor),
            valueView.centerYAnchor.constraint(equalTo: rowView.centerYAnchor)
        ])

        contentStackView.addArrangedSubview(rowView)
    }

    func appendDivider() {
        let divider = UIView()
        divider.backgroundColor = SpectrumPalette.panelBorderGlow.withAlphaComponent(0.3)
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        contentStackView.addArrangedSubview(divider)
    }

    func appendActionButton(title: String, style: ActionButtonStyle = .primary,
                             handler: @escaping () -> Void) {
        let button = GlowingActionButton(title: title, style: style)
        button.onTapped = { [weak self] in
            handler()
            self?.dismissWithAnimation()
        }
        actionStackView.addArrangedSubview(button)
    }

    // MARK: - Presentation
    func presentInWindow() {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.windows.first else { return }

        window.addSubview(self)

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.85,
                       initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.backdropView.alpha = 1
            self.contentPanel.alpha = 1
            self.contentPanel.transform = .identity
        }
    }

    func dismissWithAnimation(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn) {
            self.backdropView.alpha = 0
            self.contentPanel.alpha = 0
            self.contentPanel.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        } completion: { _ in
            self.removeFromSuperview()
            completion?()
        }
    }

    @objc private func backdropTapped() {
        // Optionally dismiss on backdrop tap
    }
}

// MARK: - Button Style
enum ActionButtonStyle {
    case primary
    case secondary
    case danger
    case success
}

// MARK: - Glowing Action Button
final class GlowingActionButton: UIView {

    var onTapped: (() -> Void)?

    private let label = UILabel()

    init(title: String, style: ActionButtonStyle) {
        super.init(frame: .zero)

        let height = ProportionAnchorKit.adaptiveUnit(48)
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: height).isActive = true

        layer.cornerRadius = height / 2
        clipsToBounds = true

        // Gradient colors based on style
        switch style {
        case .primary:
            backgroundColor = SpectrumPalette.buttonPrimary
            layer.borderColor = SpectrumPalette.buttonHighlight.cgColor
        case .secondary:
            backgroundColor = UIColor.white.withAlphaComponent(0.1)
            layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        case .danger:
            backgroundColor = SpectrumPalette.buttonDanger
            layer.borderColor = UIColor(red: 1.0, green: 0.4, blue: 0.5, alpha: 0.6).cgColor
        case .success:
            backgroundColor = SpectrumPalette.buttonSuccess
            layer.borderColor = UIColor(red: 0.3, green: 0.9, blue: 0.5, alpha: 0.6).cgColor
        }

        layer.borderWidth = 1.5

        label.text = title
        label.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(16), weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
        isUserInteractionEnabled = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    @objc private func handleTap() {
        // Button press animation
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.8
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = .identity
                self.alpha = 1.0
            } completion: { _ in
                self.onTapped?()
            }
        }
    }
}
