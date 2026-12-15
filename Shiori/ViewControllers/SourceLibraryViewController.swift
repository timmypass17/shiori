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


class SourceLibraryViewController: UIViewController {

    private let searchController = UISearchController(searchResultsController: nil)

    private lazy var layoutMenuButton = UIBarButtonItem(
        image: UIImage(systemName: "ellipsis"),
        menu: createLayoutMenu()
    )

    // Hashable must be nonisolated (UIKit view controllers are @MainActor, so Section also inherits @MainActor. Apple requires these identifiers to be Sendable, meaning they can safely cross concurrency boundaries. An actor-isolated Hashable conformance cannot satisfy that requirement
    enum Section: nonisolated Hashable, Sendable {
        case main
    }

    enum LayoutMode {
        case grid
        case list
    }

    var dataSource: SourceLibraryDataSource! = nil

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: createLayout())
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.backgroundColor = UIColor(resource: .background)
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        return collectionView
    }()

    private var layoutMode: LayoutMode = .grid

    let sourceType: SourceType
    let suwayomiClient: SuwayomiClient

    private var mangaType: FetchSourceMangaType = .popular
    private var searchTask: Task<Void, Never>?
    private var mangasTask: Task<Void, Never>?
    private var page: Int = 1
    private var hasNextPage: Bool = true
    private var query: String? = nil

    private let spinnerIndicator: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    init(sourceType: SourceType, suwayomiClient: SuwayomiClient) {
        self.sourceType = sourceType
        self.suwayomiClient = suwayomiClient
        // must initialize all subclass properties before calling super.init
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = sourceType.name
        view.addSubview(collectionView)

        collectionView.register(
            MangaBrowseControlsHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: MangaBrowseControlsHeaderView.reuseIdentifier
        )

        setupDataSource()

        loadInitialMangas(mangaType: mangaType)

        setupSearch()

        if #available(iOS 26.0, *) {
            // pinnedTrailingGroup allows you to position items on the trailing side of overflow and search items
            navigationItem.pinnedTrailingGroup = UIBarButtonItemGroup(
                barButtonItems: [layoutMenuButton],
                representativeItem: nil
            )
        } else {
            navigationItem.rightBarButtonItem = layoutMenuButton
        }

        view.addSubview(spinnerIndicator)
        NSLayoutConstraint.activate([
            spinnerIndicator.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            spinnerIndicator.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor)
        ])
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

    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search..."

        navigationItem.searchController = searchController

        if #available(iOS 26.0, *) {
            navigationItem.preferredSearchBarPlacement = .integratedButton
        }

        definesPresentationContext = true
    }
}

extension SourceLibraryViewController: UISearchResultsUpdating {
    
    func updateSearchResults(for searchController: UISearchController) {
        guard let newQuery = searchController.searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !newQuery.isEmpty,
              self.query != newQuery
        else { return }

        self.query = newQuery
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            self?.loadInitialMangas(mangaType: .search, query: newQuery)
        }

    }
}

extension SourceLibraryViewController {

    private func createLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { [weak self] sectionIndex, layoutEnvironment in
            guard let self = self else { return nil }

            switch self.layoutMode {
            case .grid:
                let itemSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(0.33),
                    heightDimension: .fractionalHeight(1.0)
                )
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                item.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5)

                let groupSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .fractionalWidth(0.45) // 2/3 ratio. notice we used fractionalWidth
                )
                let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])

                let section = NSCollectionLayoutSection(group: group)

                let headerSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .estimated(44)
                )
                let header = NSCollectionLayoutBoundarySupplementaryItem(
                    layoutSize: headerSize,
                    elementKind: UICollectionView.elementKindSectionHeader,
                    alignment: .top
                )

                header.pinToVisibleBounds = true
                section.boundarySupplementaryItems = [header]

                return section

            case .list:
                let config = UICollectionLayoutListConfiguration(appearance: .plain)
                return NSCollectionLayoutSection.list(using: config, layoutEnvironment: layoutEnvironment)
            }
        }
    }

    private func toggleLayout(_ layoutMode: LayoutMode) {
        guard self.layoutMode != layoutMode else { return }
        self.layoutMode = layoutMode
        collectionView.setCollectionViewLayout(createLayout(), animated: true)

        var snapshot = dataSource.snapshot()
        snapshot.reloadItems(snapshot.itemIdentifiers)
        dataSource.apply(snapshot, animatingDifferences: false)
    }
}

extension SourceLibraryViewController {

    func setupDataSource() {
        let gridCellRegistration = createCellRegistration(for: MangaGridCollectionViewCell.self)
        let listCellRegistration = createCellRegistration(for: MangaListCollectionViewCell.self)

        dataSource = SourceLibraryDataSource(collectionView: collectionView) {
            [weak self] (collectionView: UICollectionView, indexPath: IndexPath, manga: MangaType) -> UICollectionViewCell? in
            // dequeueConfiguredReusableCell is modern cell registration (not available to tableview)
            // - no need for reuseidentifier, manual cell registration, manual casting

            if self?.layoutMode == .grid {
                return collectionView.dequeueConfiguredReusableCell(using: gridCellRegistration, for: indexPath, item: manga)
            } else {
                return collectionView.dequeueConfiguredReusableCell(using: listCellRegistration, for: indexPath, item: manga)
            }
        }

        dataSource.headerDelegate = self
    }

    private func createCellRegistration<Cell: MangaCollectionViewCell>(
        for cellType: Cell.Type
    ) -> UICollectionView.CellRegistration<Cell, MangaType> {
        UICollectionView.CellRegistration<Cell, MangaType> { cell, indexPath, manga in
            let imageURL = manga.thumbnailUrl.flatMap {
                URL(string: "\(SuwayomiClient.baseUrl)\($0)")
            }

            cell.update(
                title: manga.title,
                imageURL: imageURL
            )
        }
    }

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
                print("timmy fetching..")
                let response = try await suwayomiClient.fetchSourceManga(source: sourceType.id, type: type, query: query, page: page)
                guard !Task.isCancelled else { return } // discard results from cancelled requests
                print("timmy fetching done")

                appendMangas(response.mangas)
                hasNextPage = response.hasNextPage
                self.page = page + 1
            } catch {
                print("Error fetching manga: \(error)")
            }
        }
    }

    func appendMangas(_ mangas: [MangaType]) {
        var snapshot = dataSource.snapshot()

//        if !snapshot.sectionIdentifiers.contains(.main) {
//            snapshot.appendSections([.main])
//        }

        snapshot.appendItems(mangas, toSection: .main)

        dataSource.apply(snapshot, animatingDifferences: false)
    }
}

class SourceLibraryDataSource: UICollectionViewDiffableDataSource<SourceLibraryViewController.Section, MangaType> {

    weak var headerDelegate: MangaBrowseControlsHeaderViewDelegate?

    override func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: MangaBrowseControlsHeaderView.reuseIdentifier,
            for: indexPath
        ) as! MangaBrowseControlsHeaderView

        header.delegate = headerDelegate
//        header.titleLabel.text = "Section \(indexPath.section)"
        return header
    }
}

extension SourceLibraryViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let manga = dataSource.itemIdentifier(for: indexPath) {
            let mangaDetailVC = MangaDetailViewController(suwayomiClient: suwayomiClient, mangaType: manga)
            navigationController?.pushViewController(mangaDetailVC, animated: true)
        }
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let threshold = 20
        guard indexPath.item >= dataSource.snapshot().numberOfItems(inSection: .main) - threshold else { return }
        getMangas(type: mangaType, page: page)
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

        var emptySnapshot = NSDiffableDataSourceSnapshot<Section, MangaType>()
        emptySnapshot.appendSections([.main])
        dataSource.apply(emptySnapshot, animatingDifferences: true)

        getMangas(type: mangaType, query: query, page: page, showSpinner: true)
    }

    func mangaBrowseControlsHeaderView(_ sender: MangaBrowseControlsHeaderView, didSelectFilterButton mangaType: FetchSourceMangaType) {

    }
}
