import Foundation

class ContentBlockerRequestHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        let extensionItem = NSExtensionItem()
        if let path = Bundle.main.path(forResource: "blockerList", ofType: "json") {
            let url = URL(fileURLWithPath: path)
            if let attachment = NSItemProvider(contentsOf: url) {
                extensionItem.attachments = [attachment]
                context.completeRequest(returningItems: [extensionItem], completionHandler: nil)
                return
            }
        }
        context.completeRequest(returningItems: [], completionHandler: nil)
    }
}
