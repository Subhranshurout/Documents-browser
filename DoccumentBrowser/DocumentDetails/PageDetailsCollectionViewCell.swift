//
//  PageDetailsCollectionViewCell.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import UIKit

class PageDetailsCollectionViewCell: UICollectionViewCell {

    //MARK: - Outlets
    @IBOutlet weak var pageThumbnail: UIImageView!
    @IBOutlet weak var pageCountLbl: UILabel!

    //MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        pageThumbnail.contentMode = .scaleAspectFit
        pageThumbnail.clipsToBounds = true
    }

    //MARK: - Configuration

    func configure(with page: PageEntity) {
        pageCountLbl.text = "Page \(page.pageNumber)"
        pageThumbnail.image = PersistenceController.image(at: page.thumbnailPath)
    }
}
