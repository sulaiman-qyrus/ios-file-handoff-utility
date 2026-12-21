import UIKit
import UniformTypeIdentifiers

/// Starts the utility's single-window interface.
@main
@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    /// Installs the file handoff view as the root controller.
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UINavigationController(rootViewController: FileHandoffViewController())
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

/// Copies a file selected in Files and lets the user share that copy.
@MainActor
final class FileHandoffViewController: UIViewController, UIDocumentPickerDelegate {
    private let status = UILabel()
    private let shareButton = UIButton(type: .system)
    private var selectedFile: URL?

    /// Creates the picker controls and the selected filename label.
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "File Handoff"
        view.backgroundColor = .systemBackground
        let chooseButton = UIButton(type: .system)
        chooseButton.setTitle("Choose File", for: .normal)
        chooseButton.addTarget(self, action: #selector(chooseFile), for: .touchUpInside)
        status.text = "Choose a file from Files."
        status.font = .preferredFont(forTextStyle: .body)
        status.adjustsFontForContentSizeCategory = true
        status.textAlignment = .center
        status.numberOfLines = 0
        shareButton.setTitle("Share File", for: .normal)
        shareButton.isEnabled = false
        shareButton.addTarget(self, action: #selector(shareFile), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [chooseButton, status, shareButton])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            chooseButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            shareButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
    }

    /// Opens the document picker in copy mode.
    @objc private func chooseFile() {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.data], asCopy: true)
        picker.delegate = self
        present(picker, animated: true)
    }

    /// Records the imported copy without converting the file contents.
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let file = urls.first else { return }
        selectedFile = file
        status.text = file.lastPathComponent
        shareButton.isEnabled = true
    }

    /// Opens the system share sheet for the imported file.
    @objc private func shareFile() {
        guard let selectedFile else { return }
        let sheet = UIActivityViewController(activityItems: [selectedFile], applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = shareButton
        sheet.popoverPresentationController?.sourceRect = shareButton.bounds
        present(sheet, animated: true)
    }
}
