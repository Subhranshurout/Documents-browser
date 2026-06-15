//
//  PageViewerViewController.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import UIKit
import CoreData

class PageViewerViewController: UIViewController {

    //MARK: - Outlets
    @IBOutlet weak var pageImageView: UIImageView!
    @IBOutlet weak var ocrTextLbl: UILabel!

    var pageObjectID: NSManagedObjectID?

    private var page: PageEntity? {
        guard let pageObjectID else { return nil }
        return PersistenceController.shared.context.object(with: pageObjectID) as? PageEntity
    }

    //MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        pageImageView.contentMode = .scaleAspectFit
        ocrTextLbl.numberOfLines = 0
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadPage()
    }
}

//MARK: - Actions & Helper functions

extension PageViewerViewController {

    private func loadPage() {
        guard let page else { return }

        pageImageView.image = PersistenceController.fullPageImage(for: page)
        ocrTextLbl.text = page.ocrText ?? ""
    }

    @IBAction func backBtnTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
}
