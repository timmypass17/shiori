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

    private lazy var nextChapterButton: UIBarButtonItem = {
        return UIBarButtonItem(
            image: UIImage(systemName: "forward.end"),
            primaryAction: UIAction { [weak self] _ in
                self?.goToNextChapter()
            }
        )
    }()

    private lazy var previousChapterButton: UIBarButtonItem = {
        return UIBarButtonItem(
            image: UIImage(systemName: "backward.end"),
            primaryAction: UIAction { [weak self] _ in
                self?.goToPreviousChapter()
            }
        )
    }()

    private let toolbar = UIToolbar()
    private let pageSlider = PageSliderView()
    private lazy var sliderItem = UIBarButtonItem(customView: pageSlider)

    private let spinnerIndicator: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        return spinner
    }()

    private lazy var chapterSelectorButton: ChapterSelectorButton = {
        var options: [UIMenuElement] = []
        for (index, chapter) in self.chapters.enumerated() {
            let option = UIAction(
                title: chapter.name,
                subtitle: chapter.scanlator,
                identifier: UIAction.Identifier("\(chapter.id)")
            ) { [weak self] _ in
                self?.selectChapter(at: index)
            }
            options.append(option)
        }

        let menu = UIMenu(title: self.mangaTitle, children: options)

        let chapterSelectorButton = ChapterSelectorButton(frame: .zero)
        chapterSelectorButton.menu = menu
        chapterSelectorButton.showsMenuAsPrimaryAction = true // Opens on tap instead of long-press
//        chapterSelectorButton.changesSelectionAsPrimaryAction = true
        return chapterSelectorButton
    }()

    enum ReadingDirection {
        case horizontal
        case vertical
    }

    nonisolated enum Section: Hashable {
        case main
    }

    private var dataSource: UICollectionViewDiffableDataSource<Section, String>!

    private let mangaTitle: String
    private var chapters: [ChapterType]
    private var currentChapterIndex: Int = 0
    private var currentChapter: ChapterType {
        return chapters[currentChapterIndex]
    }

    private var pages: [String] = []
    private var currentPageIndex: Int? = nil

    private let suwayomiClient: SuwayomiClient
    private var chapterPagesTask: Task<Void, Never>?

    var isReaderControlsHidden = false

    init(mangaTitle: String, currentChapterIndex: Int, chapters: [ChapterType], suwayomiClient: SuwayomiClient) {
        self.mangaTitle = mangaTitle
        self.currentChapterIndex = currentChapterIndex
        self.chapters = chapters
        self.suwayomiClient = suwayomiClient
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.titleView = chapterSelectorButton
        navigationItem.rightBarButtonItem = settingsButton
        collectionView.backgroundColor = UIColor(resource: .background)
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
        loadChapter(chapterId: currentChapter.id)
        chapterSelectorButton.update(chapter: currentChapter)

        view.addSubview(toolbar)
        view.addSubview(spinnerIndicator)
        toolbar.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            spinnerIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinnerIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])

        toolbar.items = [
            previousChapterButton,
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            sliderItem,
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            nextChapterButton
        ]

        updateButtons()

        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(handleReaderTap(_:))
        )

        tapGesture.cancelsTouchesInView = false // allow underlying view to still receive touch events
        collectionView.addGestureRecognizer(tapGesture)
    }

    @objc private func handleReaderTap(_ gesture: UITapGestureRecognizer) {
        guard !pages.isEmpty else { return }

        let location = gesture.location(in: collectionView)
        let bounds = collectionView.bounds

        // bounds.minX increases as user scrolls horizontally
        let leftBoundary = bounds.minX + bounds.width / 3
        let rightBoundary = bounds.minX + bounds.width * 2 / 3
        
        switch location.x {
        case ..<leftBoundary:
            showPreviousPage()
        case ..<rightBoundary:
            toggleReaderControls()
        default:
            showNextPage()
        }
    }

    func toggleReaderControls() {
        if let navigationController {
            navigationController.setNavigationBarHidden(!isReaderControlsHidden, animated: true)
        }

        toggleToolbar()
        isReaderControlsHidden.toggle()
    }

    private func toggleToolbar() {
        if isReaderControlsHidden {
            toolbar.isHidden = false
            toolbar.alpha = 0
            toolbar.transform = CGAffineTransform(
                translationX: 0,
                y: toolbar.bounds.height    // position toolbar down initially
            )
        }

        UIView.animate(
            withDuration: 0.25,
            delay: 0,
            options: [.curveEaseInOut, .beginFromCurrentState]
        ) {
            self.toolbar.alpha = isReaderControlsHidden ? 1 : 0
            self.toolbar.transform = isReaderControlsHidden
                ? .identity // reset transform to default state (meaning it returns the toolbar to its original position)
                : CGAffineTransform(translationX: 0, y: self.toolbar.bounds.height) // move toolbar down
        } completion: { _ in
//            self.toolbar.isHidden = !shouldShow
        }
    }

    func showNextPage() {
        changePage(by: 1)
    }

    func showPreviousPage() {
        changePage(by: -1)
    }

    private func changePage(by offset: Int) {
        guard let currentPageIndex else { return }

        let nextIndex = currentPageIndex + offset
        guard pages.indices.contains(nextIndex) else { return }

        selectPage(at: nextIndex)
        prefetchPages(at: [nextIndex + offset])
    }

    private func selectPage(at index: Int) {
        guard pages.indices.contains(index) else { return }
        self.currentPageIndex = index
        updatePageOffset(pageIndex: index)
    }

    func goToNextChapter() {
        selectChapter(at: currentChapterIndex + 1)
    }

    func goToPreviousChapter() {
        selectChapter(at: currentChapterIndex - 1)
    }

    private func selectChapter(at index: Int) {
        guard chapters.indices.contains(index) else { return }

        currentChapterIndex = index
        chapterSelectorButton.update(chapter: currentChapter)
        loadChapter(chapterId: currentChapter.id)
        updateButtons()

    }


    func updateButtons() {
        nextChapterButton.isEnabled = currentChapterIndex + 1 < chapters.count
        previousChapterButton.isEnabled = currentChapterIndex - 1 >= 0
    }

    func loadChapter(chapterId: Int) {
        chapterPagesTask?.cancel()
        chapterPagesTask = Task { [weak self] in
            guard let self else { return }
            do {
                pages = []
                currentPageIndex = nil
                applySnapshot(pages: pages)
                pageSlider.update(currentPageIndex: nil, pageCount: nil)
                updatePageOffset(pageIndex: 0)

                spinnerIndicator.startAnimating()
                defer { spinnerIndicator.stopAnimating() }

                let result = try await suwayomiClient.fetchChapterPages(chapterId: chapterId)
                guard !Task.isCancelled else { return }
                
                pages = result.pages
                currentPageIndex = 0
                applySnapshot(pages: pages)
                pageSlider.update(currentPageIndex: 0, pageCount: result.pages.count)
//                chapterSelectorButton.update(chapter: currentChapter)
                // Prefetch 2nd page incase user uses tap gestures
                prefetchPages(at: [1])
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

    // Tap gesture doesn't trigger prefetch callback, call it manually
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        prefetchPages(at: indexPaths.map(\.row))
    }

    private func prefetchPages(at indices: [Int]) {
        let urls: [URL] = indices.compactMap { index in
            guard pages.indices.contains(index) else { return nil }
            return URL(string: "\(SuwayomiClient.baseUrl)\(pages[index])")
        }

        print("Timmy prefetching: \(indices)")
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
        guard pageWidth > 0, !pages.isEmpty else { return }

        // Dividing by width and rounding gives the index of the cell occupying >50% of the screen
        let index = Int(round(scrollView.contentOffset.x / pageWidth))
        // Clamp the value to prevent out-of-bounds during rubber-banding/bouncing
        let clampedIndex = max(0, min(index, pages.count - 1))

        currentPageIndex = clampedIndex
        pageSlider.update(currentPageIndex: clampedIndex)
    }

    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        guard let pageCell = (cell as? MangaPageCollectionViewCell) else { return }
        pageCell.resetZoom()
    }
}

extension MangaReaderViewController: PageSliderViewDelegate {
    func pageSliderView(_ sender: PageSliderView, pageIndexDidChange pageIndex: Int) {
        currentPageIndex = pageIndex
        updatePageOffset(pageIndex: pageIndex)
    }

    func updatePageOffset(pageIndex: Int) {
        let pageWidth = collectionView.bounds.width
        let targetX = CGFloat(pageIndex) * pageWidth
        let offset = CGPoint(x: targetX, y: collectionView.contentOffset.y)
        collectionView.setContentOffset(offset, animated: false)
    }
}
