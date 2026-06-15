//
//  CompositionalLayout.swift
//  DoccumentBrowser
//
//  Created by bubu on 13/06/26.
//

import UIKit

struct CompositionalLayout {

    static func docsGridLayout(columns: Int = 1, itemHeight: CGFloat = 80) -> UICollectionViewCompositionalLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0 / CGFloat(columns)),
            heightDimension: .absolute(itemHeight)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(itemHeight)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: columns)
        group.interItemSpacing = .fixed(10)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 10
        return UICollectionViewCompositionalLayout(section: section)
    }

    static func pagesGridLayout() -> UICollectionViewCompositionalLayout {
        docsGridLayout(columns: 2, itemHeight: 182)
    }
}
