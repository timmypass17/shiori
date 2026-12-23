//
//  BrowseDetailViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//
// Xcode 26 project templates default to MainActor isolation. When enabled, unannotated declarations in your module are implicitly main-actor isolated.
// - Most UI-related code should run on main thread, so that is why Swift now assumes MainActor isolation by default now
// - nonisolated means the code does not belong to a specific actor and can be accessed from any actor without an actor hop.
// @MainActor - Access must happen on the main actor.
// nonisolated - Access doesn't require a specific actor.
// Sendable - Values can safely cross concurrency boundaries. Means it shouldn't be restricted to just MainActor
// Hashable - Values can be compared and hashed.
import UIKit


class SourceLibraryViewController: LibraryViewController<MangaSummary> {

    var mangas: [MangaSummary] = []

    private lazy var layoutMenuButton = UIBarButtonItem(
        image: UIImage(systemName: "ellipsis"),
        menu: createLayoutMenu()
    )

    let sourceType: SourceType
    private var mangaType: FetchSourceMangaType = .popular
    private var searchTask: Task<Void, Never>?
    private var mangasTask: Task<Void, Never>?
    private var page: Int = 1
    private var hasNextPage: Bool = true
    private var query: String? = nil
    
    init(sourceType: SourceType, suwayomiClient: SuwayomiClient) {
        self.sourceType = sourceType
        // must initialize all subclass properties before calling super.init
        super.init(suwayomiClient: suwayomiClient)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = sourceType.name

        collectionView.register(
            MangaBrowseControlsHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: MangaBrowseControlsHeaderView.reuseIdentifier
        )

        collectionView.setCollectionViewLayout(createLayout(layoutMode: layoutMode, showsHeader: true), animated: false)
        setupDataSource()
        dataSource.headerDelegate = self

        loadInitialMangas(mangaType: mangaType)

        if #available(iOS 26.0, *) {
            // pinnedTrailingGroup allows you to position items on the trailing side of overflow and search items
            navigationItem.pinnedTrailingGroup = UIBarButtonItemGroup(
                barButtonItems: [layoutMenuButton],
                representativeItem: nil
            )
        } else {
            navigationItem.rightBarButtonItem = layoutMenuButton
        }
    }
    
    private func createLayoutMenu() -> UIMenu {
        let gridAction = UIAction(
            title: "Grid",
            image: UIImage(systemName: "square.grid.2x2"),
            state: layoutMode == .grid  ? .on : .off
        ) { [weak self] _ in
            self?.toggleLayout(.grid)
        }

        let listAction = UIAction(
            title: "List",
            image: UIImage(systemName: "list.bullet"),
            state: layoutMode == .list ? .on : .off
        ) { [weak self] _ in
            self?.toggleLayout(.list)
        }


        return UIMenu(title: "Display Mode", options: .singleSelection, children: [gridAction, listAction])
    }

    override func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let searchText = searchBar.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let newQuery = searchText.isEmpty ? nil : searchText

        guard query != newQuery else { return }

        query = newQuery

        searchTask?.cancel()

        searchTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(400))
            } catch {
                return
            }

            guard let self, !Task.isCancelled else { return }

            self.loadInitialMangas(
                mangaType: newQuery == nil ? .popular : .search,
                query: newQuery
            )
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
        getMangas(type: mangaType, query: query, page: page)
    }

    override func showsUnreadCount(for layoutMode: LayoutMode) -> Bool {
        return false
    }
}

extension SourceLibraryViewController {

    private func toggleLayout(_ layoutMode: LayoutMode) {
        guard self.layoutMode != layoutMode else { return }
        self.layoutMode = layoutMode
        collectionView.setCollectionViewLayout(createLayout(layoutMode: layoutMode, showsHeader: true), animated: true)

        var snapshot = dataSource.snapshot()
        snapshot.reloadItems(snapshot.itemIdentifiers)
        dataSource.apply(snapshot, animatingDifferences: false)
    }
}

extension SourceLibraryViewController {

    func getMangas(type: FetchSourceMangaType, query: String? = nil, page: Int, showSpinner: Bool = false) {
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
                let response = try await suwayomiClient.fetchSourceManga(source: sourceType.id, type: type, query: query, page: page)
                guard !Task.isCancelled else { return } // discard results from cancelled requests

                let newMangas = response.mangas
                self.mangas.append(contentsOf: newMangas)
                self.hasNextPage = response.hasNextPage
                self.page = page + 1
                applySnapshot(items: self.mangas, isLoadingMore: response.hasNextPage)
            } catch {
                print("Error fetching manga: \(error)")
            }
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
            print("timmy loading")
            snapshot.appendItems([Item.loading])
        }
        dataSource.apply(snapshot, animatingDifferences: true)
    }

}

extension SourceLibraryViewController: MangaBrowseControlsHeaderViewDelegate {
    func mangaBrowseControlsHeaderView(_ sender: MangaBrowseControlsHeaderView, didSelectSourceMangaType mangaType: FetchSourceMangaType) {
        loadInitialMangas(mangaType: mangaType)
    }

    func loadInitialMangas(mangaType: FetchSourceMangaType, query: String? = nil) {
        mangasTask?.cancel()
        mangasTask = nil
        self.mangaType = mangaType
        self.page = 1
        self.hasNextPage = true
        self.query = query

        var emptySnapshot = NSDiffableDataSourceSnapshot<LibraryViewController<MangaSummary>.Section, Item>()
        emptySnapshot.appendSections([.main])
        dataSource.apply(emptySnapshot, animatingDifferences: true)

        getMangas(type: mangaType, query: query, page: page, showSpinner: true)
    }

    func mangaBrowseControlsHeaderView(_ sender: MangaBrowseControlsHeaderView, didSelectFilterButton mangaType: FetchSourceMangaType) {

    }
}
