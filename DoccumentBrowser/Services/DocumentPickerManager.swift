//
//  DocumentPickerManager.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import UIKit
import UniformTypeIdentifiers

//MARK: - DocumentPicker Delegate

protocol DocumentPickerDelegate: AnyObject {
    func didPickPDF(_ url: URL)
}

//MARK: - DocumentPicker Manager

final class DocumentPickerManager: NSObject {

    weak var delegate: DocumentPickerDelegate?

    func present(from viewController: UIViewController) {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf], asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        viewController.present(picker, animated: true)
    }
}

//MARK: - UIDocumentPicker Delegate

extension DocumentPickerManager: UIDocumentPickerDelegate {

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        delegate?.didPickPDF(url)
    }
}
