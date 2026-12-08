//
//  ExtensionStoresViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/8/26.
//

import UIKit

class ExtensionStoresViewController: UIViewController {

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()

    private lazy var addButton: UIBarButtonItem = {
        let showAddExtensionStoreAlert = UIAction{ [weak self] _ in
            self?.showAddExtensionStoreAlert()
        }

        return UIBarButtonItem(systemItem: .add, primaryAction: showAddExtensionStoreAlert)
    }()

    private let suwayomiClient: SuwayomiClient
    private var stores: [ExtensionStoreType] = []

    init(suwayomiClient: SuwayomiClient) {
        self.suwayomiClient = suwayomiClient
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "Extension Stores"

        tableView.dataSource = self
        tableView.register(ExtensionStoreTableViewCell.self, forCellReuseIdentifier: ExtensionStoreTableViewCell.reuseIdentifier)

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        getExtensionStores()

        navigationItem.rightBarButtonItems = [addButton]
    }

    // This view controller inherits from UIViewController, its UI methods are @MainActor-isolated. A Task { } created from that context inherits the Main Actor isolation. So tableView.reloadData() executes on the main actor, no need to use DispatchQueue.main.async
    func getExtensionStores() {
        Task {
            do {
                self.stores = try await suwayomiClient.getExtensionStores()
                tableView.reloadData()
            } catch {
                print("Failed to fetch extension stores: \(error)")
            }
        }
    }

    private func showAddExtensionStoreAlert() {
        let alert = UIAlertController(
            title: "Add Extension Store",
            message: "Enter the extension repository URL.",
            preferredStyle: .alert
        )

        alert.addTextField { textField in
            textField.placeholder = "Repository URL"
            textField.keyboardType = .URL
            textField.autocapitalizationType = .none
            textField.autocorrectionType = .no
        }

        let cancelAction = UIAlertAction(
            title: "Cancel",
            style: .cancel
        )

        let addAction = UIAlertAction(
            title: "Add",
            style: .default
        ) { [weak self] _ in
            guard let self,
                  let indexUrl = alert.textFields?.first?.text,
                  !indexUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else {
                return
            }

            Task {
                do {
                    _ = try await self.suwayomiClient.extensionStoreRepository
                        .addExtensionStore(indexUrl: indexUrl)
                    self.getExtensionStores()
                } catch {
                    print("Failed to add extension store: \(error)")
                }
            }
        }

        alert.addAction(cancelAction)
        alert.addAction(addAction)

        present(alert, animated: true)
    }
}

extension ExtensionStoresViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return stores.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ExtensionStoreTableViewCell.reuseIdentifier, for: indexPath) as! ExtensionStoreTableViewCell
        let store = stores[indexPath.row]
        cell.update(title: store.name, description: store.indexUrl)
        return cell
    }

}
