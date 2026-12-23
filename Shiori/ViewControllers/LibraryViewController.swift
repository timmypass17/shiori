//
//  MangaListViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/14/26.
//

import UIKit

enum LayoutMode {
    case grid
    case list
}

class LibraryViewController<T: MangaDisplayable>: UIViewController, UICollectionViewDelegate, UISearchBarDelegate, UISearchResultsUpdating {

    lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: createLayout(layoutMode: .grid, showsHeader: false))
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.backgroundColor = UIColor(resource: .background)
//        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()

    private let searchController = UISearchController(searchResultsController: nil)

    let spinnerIndicator: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        return spinner
    }()

    // Hashable must be nonisolated (UIKit view controllers are @MainActor, so Section also inherits @MainActor. Apple requires these identifiers to be Sendable, meaning they can safely cross concurrency boundaries. An actor-isolated Hashable conformance cannot satisfy that requirement
    enum Section: nonisolated Hashable, Sendable {
        case main
    }

    enum Item: nonisolated Hashable {
        case content(T)
        case loading
    }

    var layoutMode: LayoutMode = .grid

    var dataSource: MangaDataSource<T>!

    let suwayomiClient: SuwayomiClient

    init(suwayomiClient: SuwayomiClient) {
        self.suwayomiClient = suwayomiClient
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.delegate = self

        view.addSubview(collectionView)
        view.addSubview(spinnerIndicator)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            spinnerIndicator.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            spinnerIndicator.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor)
        ])

        setupSearch()
        
    }

    func createLayout(layoutMode: LayoutMode, showsHeader: Bool) -> UICollectionViewLayout {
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

                if showsHeader {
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
                }

                return section

            case .list:
                let config = UICollectionLayoutListConfiguration(appearance: .plain)
                return NSCollectionLayoutSection.list(using: config, layoutEnvironment: layoutEnvironment)
            }
        }
    }

    func setupDataSource() {
        let gridCellRegistration = UICollectionView.CellRegistration<MangaGridCollectionViewCell, T> { cell, indexPath, manga in

            let imageURL = manga.thumbnailUrl.flatMap {
                URL(string: "\(SuwayomiClient.baseUrl)\($0)")
            }

            cell.update(
                title: manga.title,
                imageURL: imageURL,
                unreadCount: manga.unreadCount,
                showUnreadCount: self.showsUnreadCount(for: .grid)
            )
        }
        let listCellRegistration = UICollectionView.CellRegistration<MangaListCollectionViewCell, T> { cell, indexPath, manga in

            let imageURL = manga.thumbnailUrl.flatMap {
                URL(string: "\(SuwayomiClient.baseUrl)\($0)")
            }

            cell.update(
                title: manga.title,
                imageURL: imageURL
            )
        }
        let loadingRegistration = UICollectionView.CellRegistration<LoadingCell, Void> { cell, _, _ in
            cell.startAnimating()
        }

        dataSource = MangaDataSource<T>(collectionView: collectionView) {
            [weak self] (collectionView: UICollectionView, indexPath: IndexPath, item: Item) -> UICollectionViewCell? in
            // dequeueConfiguredReusableCell is modern cell registration (not available to tableview)
            // - no need for reuseidentifier, manual cell registration, manual casting

            switch item {
            case .content(let manga):
                if self?.layoutMode == .grid {
                    return collectionView.dequeueConfiguredReusableCell(using: gridCellRegistration, for: indexPath, item: manga)
                } else {
                    return collectionView.dequeueConfiguredReusableCell(using: listCellRegistration, for: indexPath, item: manga)
                }
            case .loading:
                return collectionView.dequeueConfiguredReusableCell(using: loadingRegistration, for: indexPath, item: ())
            }
        }
    }

    func showsUnreadCount(for layoutMode: LayoutMode) -> Bool {
        switch layoutMode {
        case .grid:
            return true
        case .list:
            return false
        }
    }

    func setupSearch() {
        searchController.searchBar.delegate = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search..."
        searchController.searchResultsUpdater = self
        
        navigationItem.searchController = searchController

        if #available(iOS 26.0, *) {
            navigationItem.preferredSearchBarPlacement = .integratedButton
        }

        definesPresentationContext = true
    }

    // Swift pattern for creating abstract-like base class. We want to REQUIRE subclass to provide implementation
    func updateSearchResults(for searchController: UISearchController) {
        fatalError("Subclasses must override updateSearchResults")
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        fatalError("Subclasses must override searchBarSearchButtonClicked")
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        fatalError("Subclasses must override didSelectItemAt")
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        fatalError("Subclasses must override willDisplay")
    }
}

class MangaDataSource<T: MangaDisplayable>: UICollectionViewDiffableDataSource<LibraryViewController<T>.Section, LibraryViewController<T>.Item> {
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

    // Shared data source functionality
}
