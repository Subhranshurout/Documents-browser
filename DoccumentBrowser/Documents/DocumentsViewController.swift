//
//  DocumentsViewController.swift
//  DoccumentBrowser
//
//  Created by bubu on 12/06/26.
//

import UIKit
import CoreData

class DocumentsViewController: UIViewController {

    //MARK: - Outlets
    @IBOutlet weak var docsCollection: UICollectionView!

    private var documents: [DocumentEntity] = []
    private let pickerManager = DocumentPickerManager()
    private var loaderView: UIView?

    //MARK: - View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        pickerManager.delegate = self
        setupCollectionView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadDocuments()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "DocumentDetailsViewController",
              let detailsVC = segue.destination as? DocumentDetailsViewController,
              let document = sender as? DocumentEntity else { return }

        detailsVC.documentObjectID = document.objectID
    }
}

//MARK: - Actions & Helper functions

extension DocumentsViewController {

    private func setupCollectionView() {
        docsCollection.collectionViewLayout = CompositionalLayout.docsGridLayout()
        docsCollection.dataSource = self
        docsCollection.delegate = self
        docsCollection.register(
            UINib(nibName: "DocsCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "DocsCollectionViewCell"
        )
    }

    @IBAction func addDocument(_ sender: UIButton) {
        pickerManager.present(from: self)
    }

    private func loadDocuments() {
        documents = PersistenceController.shared.fetchAllDocuments()
        docsCollection.reloadData()
    }

    private func showLoader() {
        let overlay = UIView(frame: view.bounds)
        overlay.backgroundColor = UIColor.black.withAlphaComponent(0.3)

        let spinner = UIActivityIndicatorView(style: .large)
        spinner.center = overlay.center
        spinner.startAnimating()
        overlay.addSubview(spinner)

        view.addSubview(overlay)
        loaderView = overlay
        view.isUserInteractionEnabled = false
    }

    private func hideLoader() {
        loaderView?.removeFromSuperview()
        loaderView = nil
        view.isUserInteractionEnabled = true
    }

    private func showImportErrorAlert() {
        let alert = UIAlertController(
            title: "Import Failed",
            message: "Could not import the PDF. Please try again with a valid PDF file.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

//MARK: - CollectionView DataSource & Delegate

extension DocumentsViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        documents.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "DocsCollectionViewCell",
            for: indexPath
        ) as! DocsCollectionViewCell
        cell.configure(with: documents[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        performSegue(withIdentifier: "DocumentDetailsViewController", sender: documents[indexPath.item])
    }
}

//MARK: - DocumentPicker Delegate

extension DocumentsViewController: DocumentPickerDelegate {

    func didPickPDF(_ url: URL) {
        showLoader()

        PersistenceController.shared.importPDF(from: url) { [weak self] success in
            guard let self else { return }
            self.hideLoader()

            if success {
                self.loadDocuments()
            } else {
                self.showImportErrorAlert()
            }
        }
    }
}
