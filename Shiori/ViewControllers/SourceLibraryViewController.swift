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

//    func setupDataSource() {
//        let gridCellRegistration = createCellRegistration(for: MangaGridCollectionViewCell.self)
//        let listCellRegistration = createCellRegistration(for: MangaListCollectionViewCell.self)
//
//        dataSource = MangaDataSource(collectionView: collectionView) {
//            [weak self] (collectionView: UICollectionView, indexPath: IndexPath, manga: Item) -> UICollectionViewCell? in
//            // dequeueConfiguredReusableCell is modern cell registration (not available to tableview)
//            // - no need for reuseidentifier, manual cell registration, manual casting
//
//            if self?.layoutMode == .grid {
//                return collectionView.dequeueConfiguredReusableCell(using: gridCellRegistration, for: indexPath, item: manga)
//            } else {
//                return collectionView.dequeueConfiguredReusableCell(using: listCellRegistration, for: indexPath, item: manga)
//            }
//        }
//
////        dataSource.headerDelegate = self
//    }
    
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

//    private func setupSearch() {
//        searchController.searchResultsUpdater = self
//        searchController.obscuresBackgroundDuringPresentation = false
//        searchController.searchBar.placeholder = "Search..."
//
//        navigationItem.searchController = searchController
//
//        if #available(iOS 26.0, *) {
//            navigationItem.preferredSearchBarPlacement = .integratedButton
//        }
//
//        definesPresentationContext = true
//    }

    override func updateSearchResults(for searchController: UISearchController) {
        let searchText = searchController.searchBar.text?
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
        guard let manga = dataSource.itemIdentifier(for: indexPath) else { return }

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

//    private func createLayout() -> UICollectionViewLayout {
//        return UICollectionViewCompositionalLayout { [weak self] sectionIndex, layoutEnvironment in
//            guard let self = self else { return nil }
//
//            switch self.layoutMode {
//            case .grid:
//                let itemSize = NSCollectionLayoutSize(
//                    widthDimension: .fractionalWidth(0.33),
//                    heightDimension: .fractionalHeight(1.0)
//                )
//                let item = NSCollectionLayoutItem(layoutSize: itemSize)
//                item.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5)
//
//                let groupSize = NSCollectionLayoutSize(
//                    widthDimension: .fractionalWidth(1.0),
//                    heightDimension: .fractionalWidth(0.45) // 2/3 ratio. notice we used fractionalWidth
//                )
//                let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
//
//                let section = NSCollectionLayoutSection(group: group)
//
//                let headerSize = NSCollectionLayoutSize(
//                    widthDimension: .fractionalWidth(1.0),
//                    heightDimension: .estimated(44)
//                )
//                let header = NSCollectionLayoutBoundarySupplementaryItem(
//                    layoutSize: headerSize,
//                    elementKind: UICollectionView.elementKindSectionHeader,
//                    alignment: .top
//                )
//
//                header.pinToVisibleBounds = true
//                section.boundarySupplementaryItems = [header]
//
//                return section
//
//            case .list:
//                let config = UICollectionLayoutListConfiguration(appearance: .plain)
//                return NSCollectionLayoutSection.list(using: config, layoutEnvironment: layoutEnvironment)
//            }
//        }
//    }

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

                appendMangas(response.mangas)
                hasNextPage = response.hasNextPage
                self.page = page + 1
            } catch {
                print("Error fetching manga: \(error)")
            }
        }
    }

    func appendMangas(_ mangas: [MangaSummary]) {
        var snapshot = dataSource.snapshot()

//        if !snapshot.sectionIdentifiers.contains(.main) {
//            snapshot.appendSections([.main])
//        }

        snapshot.appendItems(mangas, toSection: .main)

        dataSource.apply(snapshot, animatingDifferences: false)
    }
}

//class SourceLibraryDataSource: UICollectionViewDiffableDataSource<MangaListViewController<MangaSummary>.Section, MangaSummary> {
//
//    weak var headerDelegate: MangaBrowseControlsHeaderViewDelegate?
//
//    override func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
//        let header = collectionView.dequeueReusableSupplementaryView(
//            ofKind: kind,
//            withReuseIdentifier: MangaBrowseControlsHeaderView.reuseIdentifier,
//            for: indexPath
//        ) as! MangaBrowseControlsHeaderView
//
//        header.delegate = headerDelegate
////        header.titleLabel.text = "Section \(indexPath.section)"
//        return header
//    }
//}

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

        var emptySnapshot = NSDiffableDataSourceSnapshot<LibraryViewController<MangaSummary>.Section, MangaSummary>()
        emptySnapshot.appendSections([.main])
        dataSource.apply(emptySnapshot, animatingDifferences: true)

        getMangas(type: mangaType, query: query, page: page, showSpinner: true)
    }

    func mangaBrowseControlsHeaderView(_ sender: MangaBrowseControlsHeaderView, didSelectFilterButton mangaType: FetchSourceMangaType) {

    }
}
