//
//  LibraryViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import UIKit

class MangaLibraryViewController: LibraryViewController<MangaSummary> {
    private var mangas: [MangaSummary] = []
    private var searchResults: [MangaSummary] = []

    private var searchText = ""

    private var isSearching: Bool {
        return !searchText.isEmpty
    }

    private var mangasTask: Task<Void, Never>?

    // Regular
    let first: Int = 15
    var after: String? = nil
    var condition: MangaConditionInput = .init(inLibrary: true)
    var filter: MangaFilterInput = .init(title: .init(includesInsensitive: nil))
    var order: [MangaOrderInput]? = [.init(
        by: .in_library_at,
        byType: .desc_nulls_last
    )]
    var hasNextPage = true

    // Search
    let firstSearch: Int = 10
    var afterSearch: String? = nil
    var hasNextPageSearch = true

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
            condition: condition,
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

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleUpdateLibrary(_:)),
            name: .updateLibrary,
            object: nil
        )
    }

    // https://forums.swift.org/t/default-actor-isolation-and-deinit/84511/2
    isolated deinit {
        // On iOS 9 and later, NotificationCenter automatically cleans up selector-based observers when the observer is deallocated. But you can still explicity remove it.
        NotificationCenter.default.removeObserver(self)
    }

    @objc func handleUpdateLibrary(_ notification: Notification) {
        guard let manga = notification.userInfo?["manga"] as? MangaSummary else { return }

        var snapshot = dataSource.snapshot()
        if manga.inLibrary {
            snapshot.appendItems([.content(manga)])
        } else {
            snapshot.deleteItems([.content(manga)])
        }

        dataSource.apply(snapshot, animatingDifferences: false)
        self.mangas = snapshot.itemIdentifiers.compactMap { item in
            if case .content(let manga) = item {
                return manga
            }
            return nil
        }

    }

    func loadInitialMangas(first: Int, after: String?, condition: MangaConditionInput?, filter: MangaFilterInput?, order: [MangaOrderInput]?) {
        mangasTask?.cancel()
        mangasTask = nil

        if isSearching {
            self.searchResults = []
            self.afterSearch = nil
            self.hasNextPageSearch = true
        } else {
            self.mangas = []
            self.after = nil
            self.hasNextPage = true
        }

        applySnapshot(items: [], isLoadingMore: false)

        getMangas(first: first, after: nil, condition: condition, filter: filter, order: order, showSpinner: true)
    }

    func getMangas(first: Int, after: String?, condition: MangaConditionInput?, filter: MangaFilterInput?, order: [MangaOrderInput]?, showSpinner: Bool = false) {
        print("timmy get mangas")
        guard mangasTask == nil,
              isSearching ? hasNextPageSearch : hasNextPage else { return }

        mangasTask = Task {
            if showSpinner {
                spinnerIndicator.startAnimating()
            }
            defer {
                spinnerIndicator.stopAnimating()
                mangasTask = nil
            }

            do {
                let response = try await suwayomiClient.getMangas(first: first, after: after, condition: condition, filter: filter, order: order)
                guard !Task.isCancelled else { return } // discard results from cancelled requests

                let newMangas = response.mangas.nodes

                if isSearching {
                    searchResults.append(contentsOf: newMangas)
                    self.hasNextPageSearch = response.mangas.pageInfo.hasNextPage
                    self.afterSearch = response.mangas.pageInfo.endCursor
                    applySnapshot(items: searchResults, isLoadingMore: response.mangas.pageInfo.hasNextPage)
                } else {
                    mangas.append(contentsOf: newMangas)
                    self.hasNextPage = response.mangas.pageInfo.hasNextPage
                    self.after = response.mangas.pageInfo.endCursor
                    applySnapshot(items: mangas, isLoadingMore: response.mangas.pageInfo.hasNextPage)
                }
            } catch {
                print("Error fetching manga: \(error)")
            }
        }
    }

    override func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let wasSearching = isSearching

        guard query != searchText else { return }

        searchText = query

        // Only update the snapshot when search mode changes.
        guard wasSearching != isSearching else { return }

        if isSearching {
            searchResults = []
            applySnapshot(items: [], isLoadingMore: true)
        } else {
            searchResults = []
            applySnapshot(items: mangas, isLoadingMore: true)
        }
    }

    private func applySnapshot(items: [MangaSummary], isLoadingMore: Bool) {
        let convertedItems = items.map { item in
            Item.content(item)
        }

        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
        snapshot.appendSections([.main])
        snapshot.appendItems(convertedItems)
        if isLoadingMore {
            snapshot.appendItems([Item.loading])
        }
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    override func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        searchText = query

        if isSearching {
            loadInitialMangas(
                first: firstSearch,
                after: afterSearch,
                condition: condition,
                filter: .init(title: .init(includesInsensitive: searchText)),
                order: order
            )
        } else {
            searchResults = []
            applySnapshot(items: mangas, isLoadingMore: true)
        }
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath),
              case let .content(manga) = item
              else { return }

        let mangaDetailVC = MangaDetailViewController(suwayomiClient: suwayomiClient, mangaSummary: manga)
        navigationController?.pushViewController(mangaDetailVC, animated: true)
    }

    override func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let threshold = 15
        guard indexPath.item >= dataSource.snapshot().numberOfItems(inSection: .main) - threshold else { return }

        if isSearching {
            getMangas(first: firstSearch, after: afterSearch, condition: condition, filter: .init(title: .init(includesInsensitive: searchText)), order: order)
        } else {
            getMangas(first: first, after: after, condition: condition, filter: filter, order: order)
        }
    }
}
