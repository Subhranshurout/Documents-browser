//
//  DocumentDetailsViewController.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import UIKit
import CoreData

class DocumentDetailsViewController: UIViewController {

    //MARK: - Outlets
    @IBOutlet weak var pagesCollection: UICollectionView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var highlightLbl: UILabel!
    @IBOutlet weak var matchTextView: UITextView!
    @IBOutlet weak var matchTextViewHeight: NSLayoutConstraint!

    private let matchTextMaxHeight: CGFloat = 100
    var documentObjectID: NSManagedObjectID?
    private var allPages: [PageEntity] = []
    private var pages: [PageEntity] = []

    private var document: DocumentEntity? {
        guard let documentObjectID else { return nil }
        return PersistenceController.shared.context.object(with: documentObjectID) as? DocumentEntity
    }

    
    //MARK: - View lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        setupCollectionView()
        setupTextFields()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        guard let document else { return }
        allPages = PersistenceController.shared.fetchPages(for: document)
        filterPages()
    }
    
}

//MARK: - Actions & Helper functions

extension DocumentDetailsViewController {
    
    private func setupCollectionView() {
        pagesCollection.collectionViewLayout = CompositionalLayout.pagesGridLayout()
        pagesCollection.dataSource = self
        pagesCollection.delegate = self
        pagesCollection.register(
            UINib(nibName: "PageDetailsCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "PageDetailsCollectionViewCell"
        )
    }
    
    private func setupTextFields() {
        searchTextField.delegate = self
        searchTextField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        highlightLbl.isHidden = true
        matchTextView.isEditable = false
        matchTextView.isScrollEnabled = true
        matchTextView.textContainerInset = .zero
        matchTextView.textContainer.lineFragmentPadding = 0
        setMatchTextHeight(0)
    }
    
    @objc private func searchChanged() {
        filterPages()
    }

    private func filterPages() {
        let query = searchTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if query.isEmpty {
            pages = allPages
        } else {
            pages = allPages.filter {
                ($0.ocrText ?? "").range(of: query, options: .caseInsensitive) != nil
            }
        }

        pagesCollection.reloadData()
        updateSearchResults(query: query)
    }

    private func updateSearchResults(query: String) {
        guard !query.isEmpty else {
            highlightLbl.text = ""
            matchTextView.text = ""
            highlightLbl.isHidden = true
            setMatchTextHeight(0)
            return
        }

        highlightLbl.isHidden = false

        if pages.isEmpty {
            highlightLbl.text = "No matching pages"
            matchTextView.text = ""
            setMatchTextHeight(0)
        } else {
            let numbers = pages.map { "\($0.pageNumber)" }.joined(separator: ", ")
            highlightLbl.text = "Matching pages: \(numbers)"
            matchTextView.attributedText = buildMatchText(pages: pages, query: query)
            matchTextView.setContentOffset(.zero, animated: false)
            setMatchTextHeight(matchTextMaxHeight)
        }
    }

    private func setMatchTextHeight(_ height: CGFloat) {
        matchTextViewHeight.constant = height
    }

    private func buildMatchText(pages: [PageEntity], query: String) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let font = UIFont(name: "Futura-Medium", size: 14) ?? .systemFont(ofSize: 14)

        for (index, page) in pages.enumerated() {
            if index > 0 {
                result.append(NSAttributedString(string: "\n\n"))
            }

            let prefix = "Page \(page.pageNumber): "
            result.append(NSAttributedString(string: prefix, attributes: [.font: font]))
            let snippet = snippetAroundMatch(in: page.ocrText ?? "", query: query)
            result.append(highlightedText(snippet, query: query, font: font))
        }

        return result
    }

    private func snippetAroundMatch(in text: String, query: String) -> String {
        guard let range = text.range(of: query, options: .caseInsensitive) else { return "" }

        let start = text.index(range.lowerBound, offsetBy: -20, limitedBy: text.startIndex) ?? text.startIndex
        let end = text.index(range.upperBound, offsetBy: 20, limitedBy: text.endIndex) ?? text.endIndex
        return String(text[start..<end])
    }

    private func highlightedText(_ text: String, query: String, font: UIFont) -> NSAttributedString {
        let attributed = NSMutableAttributedString(string: text, attributes: [.font: font])

        var searchRange = text.startIndex..<text.endIndex
        while let found = text.range(of: query, options: .caseInsensitive, range: searchRange) {
            attributed.addAttribute(.backgroundColor, value: UIColor.systemYellow, range: NSRange(found, in: text))
            searchRange = found.upperBound..<text.endIndex
        }

        return attributed
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "PageViewerViewController",
              let viewer = segue.destination as? PageViewerViewController,
              let page = sender as? PageEntity else { return }

        viewer.pageObjectID = page.objectID
    }

    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
}

//MARK: - CollectionView DataSource & Delegate

extension DocumentDetailsViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        pages.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "PageDetailsCollectionViewCell",
            for: indexPath
        ) as! PageDetailsCollectionViewCell
        cell.configure(with: pages[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        performSegue(withIdentifier: "PageViewerViewController", sender: pages[indexPath.item])
    }
}

//MARK: - TextField Delegate

extension DocumentDetailsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
