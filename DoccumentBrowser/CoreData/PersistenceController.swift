//
//  PersistenceController.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import CoreData
import PDFKit
import UIKit

final class PersistenceController {

    //MARK: - Singleton
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    var context: NSManagedObjectContext {
        container.viewContext
    }

    private init() {
        container = NSPersistentContainer(name: "DoccumentBrowser")
        container.loadPersistentStores { storeDescription, error in
            if let error {
                fatalError("Unresolved Core Data error: \(error.localizedDescription)")
            }

            if let url = storeDescription.url {
                print("Core Data store: \(url.path)")
                print("Core Data folder: \(url.deletingLastPathComponent().path)")
            }
        }

        context.automaticallyMergesChangesFromParent = true
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    //MARK: - Fetch & Save

    func save() {
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            print("Core Data save failed: \(error.localizedDescription)")
        }
    }

    func fetchAllDocuments() -> [DocumentEntity] {
        let request: NSFetchRequest<DocumentEntity> = DocumentEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Core Data fetch failed: \(error.localizedDescription)")
            return []
        }
    }

    func fetchPages(for document: DocumentEntity) -> [PageEntity] {
        let request: NSFetchRequest<PageEntity> = PageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "document == %@", document)
        request.sortDescriptors = [NSSortDescriptor(key: "pageNumber", ascending: true)]

        do {
            return try context.fetch(request)
        } catch {
            print("Core Data page fetch failed: \(error.localizedDescription)")
            return []
        }
    }

    //MARK: - PDF Import

    func importPDF(from sourceURL: URL, completion: @escaping (Bool) -> Void) {
        PDFImportService.importPDF(from: sourceURL, into: container, completion: completion)
    }

    //MARK: - Image Loading

    static func image(at relativePath: String?) -> UIImage? {
        guard let relativePath,
              let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }

        let imageURL = documentsURL.appendingPathComponent(relativePath)
        return UIImage(contentsOfFile: imageURL.path)
    }

    static func fullPageImage(for page: PageEntity) -> UIImage? {
        guard let document = page.document,
              let filePath = document.filePath,
              let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first,
              let pdfDocument = PDFDocument(url: documentsURL.appendingPathComponent(filePath)),
              let pdfPage = pdfDocument.page(at: Int(page.pageNumber) - 1) else {
            return image(at: page.thumbnailPath)
        }

        return pdfPage.thumbnail(of: CGSize(width: 1000, height: 1400), for: .mediaBox)
    }
}
