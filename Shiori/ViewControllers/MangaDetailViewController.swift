//
//  MangaDetailViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/9/26.
//

import UIKit

class MangaDetailViewController: UIViewController {

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .grouped)  // use .group because .plain causes sticky headers
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear // UIColor(resource: .background)
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0   // remove default spacing
        return tableView
    }()

    private lazy var downloadButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "arrow.down.circle"), primaryAction: nil)
    }()

    private lazy var sortButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "line.3.horizontal.decrease"), primaryAction: nil)
    }()

    private lazy var moreButton: UIBarButtonItem = {
        return UIBarButtonItem(image: UIImage(systemName: "ellipsis"), primaryAction: nil)
    }()

    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private lazy var mangaHeaderView: MangaInfoHeaderView = {
        let headerView = MangaInfoHeaderView()
        headerView.delegate = self
        return headerView
    }()

    enum Section: nonisolated Hashable, Sendable {
        case main
    }

    var mangaSummary: MangaSummary
    var manga: MangaType?
    var dataSource: UITableViewDiffableDataSource<Section, ChapterType>! = nil

    let suwayomiClient: SuwayomiClient

    private var backgroundImageTask: Task<Void, Never>?
    private let backgroundGradientLayer = CAGradientLayer()
    private var isShowingNavigationTitle = false

    init(suwayomiClient: SuwayomiClient, mangaSummary: MangaSummary) {
        self.suwayomiClient = suwayomiClient
        self.mangaSummary = mangaSummary
        super.init(nibName: nil, bundle: nil)
        view.backgroundColor = UIColor(resource: .background)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.rightBarButtonItems = [moreButton, sortButton, downloadButton]

        tableView.delegate = self
        tableView.register(ChapterTableViewCell.self, forCellReuseIdentifier: ChapterTableViewCell.reuseIdentifier)
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: "ChaptersHeader")

        view.addSubview(backgroundImageView)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.heightAnchor.constraint(equalToConstant: 350),

            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        tableView.tableHeaderView = mangaHeaderView
        mangaHeaderView.onHeightChange = { [weak self] in
            self?.updateTableHeaderHeight()
        }

//        self.updateTableHeader(manga: response.manga)

        updateTableHeader(mangaSummary: mangaSummary)

        setupDataSource()
        fetchMangaAndChapters()

//        updateTableHeader()
        updateBackgroundImage(thumbnailUrl: mangaSummary.thumbnailUrl)
        setupDescriptionGradient()
    }

     // UIKit calls this after the view has completed layout. Auto Layout has calculated the views' frames and bounds by that point.
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = backgroundImageView.bounds
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // add scrollView.adjustedContentInset.top to account for safe area and navigation bar insets
        // 100 to handle case where user drags down, still want bg to be visible
        let offset = scrollView.contentOffset.y + scrollView.adjustedContentInset.top + 50

        // Show title when most of the manga header has scrolled away.
        let headerHeight = tableView.tableHeaderView?.frame.height ?? 0
        let shouldShowTitle = offset > headerHeight * 0.75

        // Only update navigation bar when visibility changes.
        if shouldShowTitle != isShowingNavigationTitle {
            isShowingNavigationTitle = shouldShowTitle
            navigationItem.title = shouldShowTitle ? mangaSummary.title : nil
        }

        backgroundImageView.transform = CGAffineTransform(
            translationX: 0,
            y: -offset * 0.7
        )
    }

    private func updateBackgroundImage(thumbnailUrl: String?) {
        guard let thumbnailUrl,
              let url = URL(string: "\(SuwayomiClient.baseUrl)\(thumbnailUrl)")
                else {
            return
        }
        backgroundImageTask?.cancel()

        backgroundImageTask = Task { [weak self] in
            do {
                let image = try await ImageCache.shared.image(for: url)

                guard !Task.isCancelled, let self else {
                    return
                }

                self.backgroundImageView.image = image
            } catch {
                print("Failed to load background image: \(error)")
            }
        }
    }

    private func setupDescriptionGradient() {
        backgroundGradientLayer.colors = [
            UIColor(resource: .background).withAlphaComponent(0.75).cgColor,   // 0.5
            UIColor(resource: .background).cgColor
        ]

        backgroundGradientLayer.startPoint = CGPoint(x: 0, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 0, y: 1)

        backgroundImageView.layer.addSublayer(backgroundGradientLayer)
    }
    

    private func updateTableHeaderHeight() {
        guard let header = tableView.tableHeaderView else {
            return
        }

        let width = tableView.bounds.width

        guard width > 0 else { return }

        header.setNeedsLayout()
        header.layoutIfNeeded()

        let fittingSize = header.systemLayoutSizeFitting(
            CGSize(
                width: width,
                height: UIView.layoutFittingCompressedSize.height
            ),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        guard abs(header.frame.height - fittingSize.height) > 0.5 else {
            return
        }

        header.frame.size = CGSize(
            width: width,
            height: fittingSize.height
        )

        tableView.tableHeaderView = header
    }

    private func updateTableHeader(manga: MangaType) {
        mangaHeaderView.update(manga: manga)
        updateMangaHeaderViewFrame()
    }

    private func updateMangaHeaderViewFrame() {
        let width = tableView.bounds.width

        let targetSize = CGSize(
            width: width,
            height: UIView.layoutFittingCompressedSize.height
        )

        let fittingSize = mangaHeaderView.systemLayoutSizeFitting(
            targetSize,
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        mangaHeaderView.frame = CGRect(
            x: 0,
            y: 0,
            width: width,
            height: fittingSize.height
        )
    }

    private func updateTableHeader(mangaSummary: MangaSummary) {
        mangaHeaderView.updateTitle(title: mangaSummary.title)
        mangaHeaderView.updateThumbnail(thumbnailUrl: mangaSummary.thumbnailUrl)
        updateMangaHeaderViewFrame()
    }

    private func setupDataSource() {
        dataSource = UITableViewDiffableDataSource<Section, ChapterType>(tableView: tableView) {
            (tableView: UITableView, indexPath: IndexPath, chapter: ChapterType) -> UITableViewCell? in
            let cell = tableView.dequeueReusableCell(withIdentifier: ChapterTableViewCell.reuseIdentifier, for: indexPath) as! ChapterTableViewCell
            cell.update(chapter: chapter)
            return cell
        }
    }

    private func fetchMangaAndChapters() {
        Task {
            do {
                let response = try await suwayomiClient.fetchMangaAndChapters(
                    id: mangaSummary.id,
                    fetchManga: true,
                    fetchChapters: true
                )
                self.manga = response.manga
                self.updateTableHeader(manga: response.manga)
                applySnapshot(chapters: response.chapters)
            } catch {
                print("Error fetching manga and chapters: \(error)")
            }
        }
    }

    func applySnapshot(chapters: [ChapterType]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, ChapterType>()
        snapshot.appendSections([.main])
        snapshot.appendItems(chapters)
        dataSource.apply(snapshot, animatingDifferences: false) { [weak self] in
            // Wait until tableview finishes processing
            guard let self,
                  let header = self.tableView.headerView(forSection: 0) else {
                return
            }

            self.updateHeader(header)
        }
    }
}

extension MangaDetailViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "ChaptersHeader")!
        updateHeader(header)
        return header
    }

    private func updateHeader(_ header: UITableViewHeaderFooterView) {
        let count = dataSource.snapshot().numberOfItems(inSection: .main)

        var configuration = header.defaultContentConfiguration()
        configuration.text = "\(count) chapters"
        configuration.textProperties.color = .label

        header.contentConfiguration = configuration
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let chapters = dataSource.snapshot().itemIdentifiers(inSection: .main)
        let mangaReaderVC = MangaReaderViewController(
            mangaTitle: mangaSummary.title,
            currentChapterIndex: indexPath.row,
            chapters: chapters,
            suwayomiClient: suwayomiClient
        )
        mangaReaderVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(mangaReaderVC, animated: true)
    }
}

extension Notification.Name {
    static let updateLibrary = Notification.Name("updateLibrary")
}

extension MangaDetailViewController: MangaInfoHeaderViewDelegate {
    func mangaInfoHeaderView(_ headerView: MangaInfoHeaderView, didTapLibraryButton: Bool) {
        guard let manga else { return }
        Task {
            do {
                let updatedManga = try await suwayomiClient.updateManga(
                    id: manga.id,
                    inLibrary: !manga.inLibrary
                )

                self.manga?.inLibrary = updatedManga.inLibrary

                mangaHeaderView.updateInLibraryButton(inLibrary: updatedManga.inLibrary)
                NotificationCenter.default.post(
                    name: .updateLibrary,
                    object: self,
                    userInfo: ["manga": updatedManga]
                )
            } catch {
                print("Failed to update manga: \(error)")
            }
        }
    }
}
