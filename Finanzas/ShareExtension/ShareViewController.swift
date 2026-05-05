import UIKit
import UniformTypeIdentifiers

class ShareViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        processSharedContent()
    }

    private func processSharedContent() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let provider = extensionItem.attachments?.first else {
            close()
            return
        }

        if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) { [weak self] item, error in
                guard let text = item as? String else {
                    self?.close()
                    return
                }

                DispatchQueue.main.async {
                    self?.handleText(text)
                }
            }
        } else {
            close()
        }
    }

    private func handleText(_ text: String) {
        let parser = NotificationParser()

        if let transaction = parser.parse(text) {
            // Save to shared App Group container
            showAlert(
                title: "Transaccion guardada",
                message: "\(transaction.currency.symbol)\(transaction.amount) en \(transaction.merchant)"
            )
        } else {
            showAlert(
                title: "No se pudo parsear",
                message: "No se reconocio el formato. Puedes agregar la transaccion manualmente en la app."
            )
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.close()
        })
        present(alert, animated: true)
    }

    private func close() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}
