//
//  SourcesViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/8/26.
//

import UIKit

class SourcesViewController: UIViewController {

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()

    private let suwayomiClient: SuwayomiClient

    nonisolated enum Section: Hashable, Sendable {
//        case lastUsed // TODO: Requires sorting and getting the first item
        case multiLanguage
        case language(String)   // dynamically generated language sections
        case local

        var title: String {
            switch self {
//            case .lastUsed:
//                return "Last used"
            case .multiLanguage:
                return "Multi"
            case .language(let language):
                return Locale.current.localizedString(
                    forLanguageCode: language
                ) ?? language
            case .local:
                return "Other"
            }
        }
    }

    var dataSource: SourcesDataSource! = nil

    init(suwayomiClient: SuwayomiClient) {
        self.suwayomiClient = suwayomiClient
        super.init(nibName: nil, bundle: nil)
        title = "Sources"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.register(SourceTableViewCell.self, forCellReuseIdentifier: SourceTableViewCell.reuseIdentifier)
        tableView.delegate = self

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        let serverHost = Bundle.main.object(forInfoDictionaryKey: "SUWAYOMI_SERVER_HOST") as! String
        let serverPort = Bundle.main.object(forInfoDictionaryKey: "SUWAYOMI_SERVER_PORT") as! String

        dataSource = SourcesDataSource(tableView: tableView) { tableView, indexPath, extensionType in
            let cell = tableView.dequeueReusableCell(withIdentifier: SourceTableViewCell.reuseIdentifier, for: indexPath) as! SourceTableViewCell
            cell.update(
                title: extensionType.name,
                description: extensionType.lang,
                imageURL: URL(string: "http://\(serverHost):\(serverPort)\(extensionType.iconUrl)")
            )
            return cell
        }

        getSources()
    }

    func getSources() {
        Task {
            do {
                let sources = try await suwayomiClient.getSources()
                applySnapshot(sources: sources)
            } catch {
                // use error.localizedDescription for user facing errors
                print("Fail to get extensions: \(error)")
            }
        }
    }

    func applySnapshot(sources: [SourceType]) {
        let multiLanguage = sources.filter {
            $0.lang.lowercased() == "all"
        }

        let languageGroups = Dictionary(
            grouping: sources.filter {
                $0.lang.lowercased() != "all"
            },
            by: \.lang
        )

        var snapshot = NSDiffableDataSourceSnapshot<Section, SourceType>()

        if !multiLanguage.isEmpty {
            snapshot.appendSections([.multiLanguage])
            snapshot.appendItems(multiLanguage, toSection: .multiLanguage)
        }

        for language in languageGroups.keys.sorted() {
            let section = Section.language(language)
            snapshot.appendSections([section])

            let extensions = (languageGroups[language] ?? []).sorted { $0.name < $1.name }
            snapshot.appendItems(
                extensions,
                toSection: section
            )
        }

        // TODO: Add local sources
//        snapshot.appendSections([.local])
//        snapshot.appendItems(
//            [SourceType],
//            toSection: .local
//        )

        dataSource.apply(snapshot, animatingDifferences: true)
    }

}

final class SourcesDataSource: UITableViewDiffableDataSource<SourcesViewController.Section, SourceType> {
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sectionIdentifier(for: section)?.title
    }
}

extension SourcesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let sourceType = dataSource.itemIdentifier(for: indexPath) else { return }
        let sourceLibraryVC = SourceLibraryViewController(sourceType: sourceType, suwayomiClient: suwayomiClient)
        navigationController?.pushViewController(sourceLibraryVC, animated: true)
    }
}
