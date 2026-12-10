//
//  ExtensionsViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/8/26.
//

import UIKit

class ExtensionsViewController: UIViewController {

    private let suwayomiClient: SuwayomiClient

    nonisolated enum Section: Hashable, Sendable {
        case installed
        case multiLanguage
        case language(String)   // dynamically generated language sections

        var title: String {
            switch self {
            case .installed:
                return "Installed"

            case .multiLanguage:
                return "Multi"

            case .language(let language):
                return Locale.current.localizedString(
                    forLanguageCode: language
                ) ?? language
            }
        }
    }

    var dataSource: ExtensionDataSource! = nil

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()

    init(suwayomiClient: SuwayomiClient) {
        self.suwayomiClient = suwayomiClient
        super.init(nibName: nil, bundle: nil)
        title = "Extensions"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.register(InstalledExtensionTableViewCell.self, forCellReuseIdentifier: InstalledExtensionTableViewCell.reuseIdentifier)
        tableView.register(AvailableExtensionTableViewCell.self, forCellReuseIdentifier: AvailableExtensionTableViewCell.reuseIdentifier)

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        dataSource = ExtensionDataSource(tableView: tableView) { [weak self] tableView, indexPath, extensionType in
            guard let self else { return UITableViewCell() }
            let cell: ExtensionTableViewCell
            if extensionType.isInstalled {
                cell = tableView.dequeueReusableCell(withIdentifier: InstalledExtensionTableViewCell.reuseIdentifier, for: indexPath) as! InstalledExtensionTableViewCell
            } else {
                cell = tableView.dequeueReusableCell(withIdentifier: AvailableExtensionTableViewCell.reuseIdentifier, for: indexPath) as! AvailableExtensionTableViewCell
            }
            cell.update(
                title: extensionType.name,
                description: extensionType.versionName,
                imageURL: URL(string: "\(self.suwayomiClient.baseUrl)\(extensionType.iconUrl)")
            )
            return cell
        }

        getExtensions()
    }

    func getExtensions() {
        Task {
            do {
                let extensions = try await suwayomiClient.getExtensions()
                print("count: \(extensions)")
                applySnapshot(extensions: extensions)
            } catch {
                // use error.localizedDescription for user facing errors
                print("Fail to get extensions: \(error)")
            }
        }
    }

    func applySnapshot(extensions: [ExtensionType]) {
        let installed = extensions.filter { $0.isInstalled }
        let available = extensions.filter { !$0.isInstalled && $0.lang == "en" }    // TODO: Keep english as default, add other language later
        let multiLanguage = available.filter {
            $0.lang.lowercased() == "all"
        }

        let languageGroups = Dictionary(
            grouping: available.filter {
                $0.lang.lowercased() != "all"
            },
            by: \.lang
        )

        var snapshot = NSDiffableDataSourceSnapshot<Section, ExtensionType>()

        if !installed.isEmpty {
            snapshot.appendSections([.installed])
            snapshot.appendItems(installed, toSection: .installed)
        }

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

        dataSource.apply(snapshot, animatingDifferences: true)
    }
}

// Conforming to UITableViewDataSource requires implementing methods such as numberOfSections, numberOfRowsInSection, and cellForRowAt.
// Since UITableViewDiffableDataSource already manages these, subclass it to customize section headers instead.
final class ExtensionDataSource: UITableViewDiffableDataSource<ExtensionsViewController.Section, ExtensionType> {
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sectionIdentifier(for: section)?.title
    }
}
