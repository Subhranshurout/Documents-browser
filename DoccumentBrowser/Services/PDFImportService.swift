//
//  PDFImportService.swift
//  DoccumentBrowser
//
//  Created by bubu on 15/06/26.
//

import CoreData
import PDFKit
import UIKit
import Vision

/// Handles PDF file processing off the main actor (thumbnails + OCR).
enum PDFImportService {

    nonisolated static func importPDF(
        from sourceURL: URL,
        into container: NSPersistentContainer,
        completion: @escaping @Sendable (Bool) -> Void
    ) {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            DispatchQueue.main.async { completion(false) }
            return
        }

        let pdfFolder = documentsURL.appendingPathComponent("PDFs", isDirectory: true)
        let thumbnailsFolder = documentsURL.appendingPathComponent("Thumbnails", isDirectory: true)

        do {
            try fileManager.createDirectory(at: pdfFolder, withIntermediateDirectories: true)
            try fileManager.createDirectory(at: thumbnailsFolder, withIntermediateDirectories: true)
        } catch {
            DispatchQueue.main.async { completion(false) }
            return
        }

        let fileId = UUID().uuidString
        let fileName = "\(fileId).pdf"
        let destinationURL = pdfFolder.appendingPathComponent(fileName)

        let hasSecurityAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if hasSecurityAccess {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        do {
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
        } catch {
            DispatchQueue.main.async { completion(false) }
            return
        }

        let documentName = sourceURL.deletingPathExtension().lastPathComponent

        container.performBackgroundTask { context in
            autoreleasepool {
                guard let pdfDocument = PDFDocument(url: destinationURL), pdfDocument.pageCount > 0 else {
                    try? fileManager.removeItem(at: destinationURL)
                    DispatchQueue.main.async { completion(false) }
                    return
                }

                let document = DocumentEntity(context: context)
                document.id = UUID()
                document.name = documentName
                document.filePath = "PDFs/\(fileName)"
                document.pageCount = Int32(pdfDocument.pageCount)
                document.createdAt = Date()

                if let firstPage = pdfDocument.page(at: 0) {
                    let coverImage = firstPage.thumbnail(of: CGSize(width: 200, height: 280), for: .mediaBox)
                    document.coverThumbnailPath = writeThumbnail(
                        coverImage,
                        name: "\(fileId)-cover.jpg",
                        folder: thumbnailsFolder
                    )
                }

                for index in 0..<pdfDocument.pageCount {
                    autoreleasepool {
                        guard let pdfPage = pdfDocument.page(at: index) else { return }

                        let page = PageEntity(context: context)
                        page.id = UUID()
                        page.pageNumber = Int32(index + 1)
                        page.document = document

                        let thumbnailImage = pdfPage.thumbnail(of: CGSize(width: 200, height: 280), for: .mediaBox)
                        page.thumbnailPath = writeThumbnail(
                            thumbnailImage,
                            name: "\(fileId)-page-\(index + 1).jpg",
                            folder: thumbnailsFolder
                        )

                        let ocrImage = pdfPage.thumbnail(of: CGSize(width: 1000, height: 1400), for: .mediaBox)
                        page.ocrText = extractText(from: ocrImage)
                    }
                }

                do {
                    try context.save()
                    DispatchQueue.main.async { completion(true) }
                } catch {
                    try? fileManager.removeItem(at: destinationURL)
                    DispatchQueue.main.async { completion(false) }
                }
            }
        }
    }

    nonisolated private static func writeThumbnail(_ image: UIImage?, name: String, folder: URL) -> String? {
        guard let image, let data = image.jpegData(compressionQuality: 0.8) else { return nil }

        let fileURL = folder.appendingPathComponent(name)
        do {
            try data.write(to: fileURL, options: .atomic)
            return "Thumbnails/\(name)"
        } catch {
            return nil
        }
    }

    nonisolated private static func extractText(from image: UIImage?) -> String {
        guard let cgImage = image?.cgImage else { return "" }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try handler.perform([request])
        } catch {
            return ""
        }

        return (request.results as? [VNRecognizedTextObservation])?
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n") ?? ""
    }
}
