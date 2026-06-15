//
//  DocsCollectionViewCell.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import UIKit

class DocsCollectionViewCell: UICollectionViewCell {

    //MARK: - Outlets
    @IBOutlet weak var thumNailImgView: UIImageView!
    @IBOutlet weak var docsName: UILabel!
    @IBOutlet weak var pageCount: UILabel!

    //MARK: - Configuration

    func configure(with document: DocumentEntity) {
        docsName.text = document.name
        pageCount.text = "\(document.pageCount) pages"
        thumNailImgView.image = PersistenceController.image(at: document.coverThumbnailPath)
        thumNailImgView.contentMode = .scaleAspectFill
        thumNailImgView.clipsToBounds = true
    }
}
