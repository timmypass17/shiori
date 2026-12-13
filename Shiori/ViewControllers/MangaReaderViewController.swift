//
//  MangaReaderViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/11/26.
//

import UIKit

class MangaReaderViewController: UIViewController {

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.isPagingEnabled = true
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
//        collectionView.backgroundColor = .black
//        collectionView.isPrefetchingEnabled = 
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        return collectionView
    }()

    private lazy var settingsButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "ellipsis"), primaryAction: nil)
    }()

    private let toolbar = UIToolbar()
    private let pageSlider = PageSliderView()
    private lazy var sliderItem = UIBarButtonItem(customView: pageSlider)

    enum ReadingDirection {
        case horizontal
        case vertical
    }

    nonisolated enum Section: Hashable {
        case main
    }

    private var dataSource: UICollectionViewDiffableDataSource<Section, String>!

    private let manga: MangaType
    private var currentChapter: ChapterType
    private var chapters: [ChapterType]
    private let suwayomiClient: SuwayomiClient

    private var pages: [String] = []

    private var chapterPagesTask: Task<Void, Never>?

    init(manga: MangaType, currentChapter: ChapterType, chapters: [ChapterType], suwayomiClient: SuwayomiClient) {
        self.manga = manga
        self.currentChapter = currentChapter
        self.chapters = chapters
        self.suwayomiClient = suwayomiClient
        super.init(nibName: nil, bundle: nil)

    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.backgroundColor = UIColor(resource: .background)
        navigationItem.rightBarButtonItem = settingsButton
        collectionView.prefetchDataSource = self
        collectionView.delegate = self

        pageSlider.delegate = self

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        setupDataSource()
        loadPages(chapterId: currentChapter.id)

        view.addSubview(toolbar)
        toolbar.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        toolbar.items = [
            UIBarButtonItem(
                image: UIImage(systemName: "backward.end"),
                style: .plain,
                target: self,
                action: nil
            ),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            sliderItem,
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(
                image: UIImage(systemName: "forward.end"),
                style: .plain,
                target: self,
                action: nil
            )
        ]

        setupTopMiddleMenu()
    }

    private func setupTopMiddleMenu() {
        var options: [UIMenuElement] = []
        for chapter in chapters {
            let option = UIAction(title: chapter.name, subtitle: chapter.scanlator) { _ in
            }
            options.append(option)
        }

        let menu = UIMenu(title: manga.title, children: options)

        let chapterSelectorButton = ChapterSelectorButton(frame: .zero)
        chapterSelectorButton.menu = menu
        chapterSelectorButton.showsMenuAsPrimaryAction = true // Opens on tap instead of long-press

        navigationItem.titleView = chapterSelectorButton
    }

    func loadPages(chapterId: Int) {
        chapterPagesTask?.cancel()
        chapterPagesTask = Task {
            do {
                let result = try await suwayomiClient.fetchChapterPages(chapterId: chapterId)
                guard !Task.isCancelled else { return }

                self.currentChapter = result.chapter
                self.pages = result.pages
                pageSlider.update(current: 0, min: 0, max: result.pages.count - 1) // 0th based

                applySnapshot(pages: pages)
            } catch {
                print("Error loading pages: \(error)")
            }
        }
    }

    func setReadingDirection(_ direction: ReadingDirection) {
        guard let layout = collectionView.collectionViewLayout
                as? UICollectionViewFlowLayout else {
            return
        }

        layout.scrollDirection = direction == .horizontal ? .horizontal : .vertical
        collectionView.isPagingEnabled = direction == .horizontal
        layout.invalidateLayout()
    }

    func setupDataSource() {
        let cellRegistration = UICollectionView.CellRegistration<MangaPageCollectionViewCell, String> { cell, indexPath, page in
            cell.update(url: URL(string: "\(SuwayomiClient.baseUrl)\(page)"))
        }

        dataSource = UICollectionViewDiffableDataSource<Section, String>(collectionView: collectionView) {
            (collectionView: UICollectionView, indexPath: IndexPath, page: String) -> UICollectionViewCell? in
            return collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: page)
        }
    }

    private func applySnapshot(pages: [String]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, String>()

        snapshot.appendSections([.main])
        snapshot.appendItems(pages)

        dataSource.apply(snapshot, animatingDifferences: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else {
            return
        }

        // make page fill the entire collection view area
        layout.itemSize = collectionView.bounds.size
    }
}

extension MangaReaderViewController: UICollectionViewDataSourcePrefetching {


    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        let urls: [URL] = indexPaths.compactMap {
            guard let page = dataSource.itemIdentifier(for: $0) else { return nil }
            return URL(string: "\(SuwayomiClient.baseUrl)\(page)")
        }

//        print("Timmy prefetching: \(indexPaths)")
        Task {
            do {
                _ = try await ImageCache.shared.images(for: urls)
            } catch {
                print("Error prefetching items: \(error)")
            }
        }
    }

    // Problem: Downloads are shared
//    1. The prefetcher starts downloading page 2.
//    2. The user swipes to page 2.
//    3. MangaPageCollectionViewCell requests page 2.
//    4. ImageCache returns the existing in-flight task.
//    5. The prefetcher receives cancelPrefetchingForItemsAt.
//    If you cancel the task in ImageCache, you also cancel the download that the visible cell needs.

    // Reference counting
//    Prefetcher requests an image: increment its consumer count.
//    Visible cell requests the same image: increment its consumer count.
//    Prefetcher cancels: decrement its consumer count.
//    Cell cancels: decrement its consumer count.
//    Cancel the actual network task only when the consumer count reaches zero.

//    func collectionView(_ collectionView: UICollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) {
//        let urls: [URL] = indexPaths.compactMap {
//            guard let page = dataSource.itemIdentifier(for: $0) else { return nil }
//            return URL(string: "\(SuwayomiClient.baseUrl)\(page)")
//        }
//
//    }
}

extension MangaReaderViewController: UICollectionViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageWidth = scrollView.bounds.width
        guard pageWidth > 0 else { return }

        // Dividing by width and rounding gives the index of the cell occupying >50% of the screen
        let currentPage = Int(round(scrollView.contentOffset.x / pageWidth))

        // Clamp the value to prevent out-of-bounds during rubber-banding/bouncing
        let totalPages = collectionView.numberOfItems(inSection: 0)
        let clampedPage = max(0, min(currentPage, totalPages - 1))

        pageSlider.update(current: clampedPage)
    }
}

extension MangaReaderViewController: PageSliderViewDelegate {
    func pageSliderView(_ sender: PageSliderView, valueDidChange value: Float) {
        let pageWidth = collectionView.bounds.width
        let targetX = CGFloat(value) * pageWidth
        let offset = CGPoint(x: targetX, y: collectionView.contentOffset.y)

        collectionView.setContentOffset(offset, animated: false)
    }
}
