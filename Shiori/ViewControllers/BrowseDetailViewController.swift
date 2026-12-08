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


class BrowseDetailViewController: UIViewController {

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

    var dataSource: UICollectionViewDiffableDataSource<Section, Manga>! = nil
    var collectionView: UICollectionView! = nil

    private var layoutMode: LayoutMode = .grid

    let browseSource: BrowseSource

    init(browseSource: BrowseSource) {
        self.browseSource = browseSource
        // must initialize all subclass properties before calling super.init
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = browseSource.title
        configureHierarchy()
        configureDataSource()
        navigationItem.rightBarButtonItem = layoutMenuButton
    }

    private func createLayoutMenu() -> UIMenu {
        let gridAction = UIAction(
            title: "Icons",
            image: UIImage(systemName: "square.grid.2x2"),
            state: layoutMode == .grid  ? .on : .off
        ) { [weak self] _ in
            // Switch collection view to grid layout
            self?.toggleLayout()
        }

        let listAction = UIAction(
            title: "List",
            image: UIImage(systemName: "list.bullet"),
            state: layoutMode == .list ? .on : .off
        ) { [weak self] _ in
            // Switch collection view to list layout
            self?.toggleLayout()
        }


        return UIMenu(title: "Display Mode", options: .singleSelection, children: [gridAction, listAction])
    }
}

extension BrowseDetailViewController {
    func createGridLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.33),
                                             heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        item.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5)

        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                               heightDimension: .fractionalWidth(0.45)) // 2/3 ratio. notice we used fractionalWidth
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize,
                                                         subitems: [item])

        let section = NSCollectionLayoutSection(group: group)
        let layout = UICollectionViewCompositionalLayout(section: section)
        return layout
    }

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
                    heightDimension: .fractionalWidth(0.45)
                )
                let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
                return NSCollectionLayoutSection(group: group)

            case .list:
                let config = UICollectionLayoutListConfiguration(appearance: .plain)
                return NSCollectionLayoutSection.list(using: config, layoutEnvironment: layoutEnvironment)
            }
        }
    }

    @objc private func toggleLayout() {
        layoutMode = (layoutMode == .grid) ? .list : .grid

        // Option A: Swap to a freshly evaluated layout with animation
        collectionView.setCollectionViewLayout(createLayout(), animated: true)

        // Option B: If reusing the exact same layout instance, invalidate it inside an animation block
        // UIView.animate(withDuration: 0.3) {
        //     self.collectionView.collectionViewLayout.invalidateLayout()
        // }
    }
}

extension BrowseDetailViewController {
    func configureHierarchy() {
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: createGridLayout())
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.backgroundColor = .systemBackground
        view.addSubview(collectionView)
    }

    func configureDataSource() {
        let cellRegistration = UICollectionView.CellRegistration<TextCell, Manga> { (cell, indexPath, manga) in
            cell.label.text = "\(manga.title)"
            cell.contentView.backgroundColor = .blue
            cell.layer.borderColor = UIColor.black.cgColor
            cell.layer.borderWidth = 1
            cell.label.textAlignment = .center
            cell.label.font = UIFont.preferredFont(forTextStyle: .title1)
        }

        dataSource = UICollectionViewDiffableDataSource<Section, Manga>(collectionView: collectionView) {
            (collectionView: UICollectionView, indexPath: IndexPath, manga: Manga) -> UICollectionViewCell? in
            return collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: manga)
        }

        // initial data
        var snapshot = NSDiffableDataSourceSnapshot<Section, Manga>()
        snapshot.appendSections([.main])
        snapshot.appendItems([Manga(id: UUID(), title: "Manga 1"), Manga(id: UUID(), title: "Manga 2"), Manga(id: UUID(), title: "Manga 3"), Manga(id: UUID(), title: "Manga 4")])
        dataSource.apply(snapshot, animatingDifferences: false)
    }
}
