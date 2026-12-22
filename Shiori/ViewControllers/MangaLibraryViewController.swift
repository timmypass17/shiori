//
//  LibraryViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import UIKit

class MangaLibraryViewController: LibraryViewController<MangaSummary> {
    private var mangasTask: Task<Void, Never>?
    let first: Int = 10
    var after: String? = nil
    var filter: MangaFilterInput = .init(inLibrary: .init(equalTo: true))
    var order: [MangaOrderInput]? = [.init(
        by: .in_library_at,
        byType: .desc_nulls_last
    )]
    var hasNextPage = true

    private lazy var sortButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "line.3.horizontal.decrease"), primaryAction: nil)
    }()

    private lazy var moreButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "ellipsis"), primaryAction: nil)
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Library"
        collectionView.setCollectionViewLayout(createLayout(layoutMode: .grid, showsHeader: false), animated: false)
        setupDataSource()

        loadInitialMangas(
            first: first,
            after: after,
            filter: filter,
            order: order
        )

        if #available(iOS 26.0, *) {
            // pinnedTrailingGroup allows you to position items on the trailing side of overflow and search items
            navigationItem.pinnedTrailingGroup = UIBarButtonItemGroup(
                barButtonItems: [sortButton, moreButton],
                representativeItem: nil
            )
        } else {
            navigationItem.rightBarButtonItems = [moreButton, sortButton]
        }
    }
    

    func loadInitialMangas(first: Int, after: String?, filter: MangaFilterInput?, order: [MangaOrderInput]?) {
        mangasTask?.cancel()
        mangasTask = nil
        
        var emptySnapshot = NSDiffableDataSourceSnapshot<Section, MangaSummary>()
        emptySnapshot.appendSections([.main])
        dataSource.apply(emptySnapshot, animatingDifferences: true)

        getMangas(first: first, after: after, filter: filter, order: order, showSpinner: true)
    }

    func getMangas(first: Int, after: String?, filter: MangaFilterInput?, order: [MangaOrderInput]?, showSpinner: Bool = false) {
        guard mangasTask == nil, hasNextPage else { return }

        mangasTask = Task {
            if showSpinner {
                spinnerIndicator.startAnimating()
            }
            defer {
                spinnerIndicator.stopAnimating()
                mangasTask = nil
            }

            do {
                let response = try await suwayomiClient.getMangas(first: first, after: after, filter: filter, order: order)
                guard !Task.isCancelled else { return } // discard results from cancelled requests

                appendMangas(response.mangas.nodes)
                hasNextPage = response.mangas.pageInfo.hasNextPage
                self.after = response.mangas.pageInfo.endCursor
            } catch {
                print("Error fetching manga: \(error)")
            }
        }
    }

    func appendMangas(_ mangas: [MangaSummary]) {
        var snapshot = dataSource.snapshot()
        snapshot.appendItems(mangas, toSection: .main)
        dataSource.apply(snapshot, animatingDifferences: false)
    }

    override func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        // TODO: Filter user library
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let manga = dataSource.itemIdentifier(for: indexPath) else { return }

        let mangaDetailVC = MangaDetailViewController(suwayomiClient: suwayomiClient, mangaSummary: manga)
        navigationController?.pushViewController(mangaDetailVC, animated: true)
    }

    override func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let threshold = 15
        guard indexPath.item >= dataSource.snapshot().numberOfItems(inSection: .main) - threshold else { return }
        getMangas(first: first, after: after, filter: filter, order: order)
    }
}
