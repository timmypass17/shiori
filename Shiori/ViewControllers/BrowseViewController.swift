//
//  BrowseViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import UIKit

class BrowseViewController: SegmentedPageViewController {

    private lazy var addButton: UIBarButtonItem = {
        let addExtensionStore = UIAction(
            title: "Extension repositories",
            subtitle: "Add Mihon/Tachiyomi extensions",
            image: UIImage(systemName: "puzzlepiece.extension")
        ) { [weak self] _ in
            guard let self else { return }
            let extensionStoresVC = ExtensionStoresViewController(suwayomiClient: suwayomiClient)
            self.navigationController?.pushViewController(extensionStoresVC, animated: true)
        }

        return UIBarButtonItem(
            systemItem: .add,
            menu: UIMenu(children: [
                addExtensionStore
            ])
        )
    }()

    let suwayomiClient: SuwayomiClient

    init(suwayomiClient: SuwayomiClient, viewControllers: [UIViewController]) {
        self.suwayomiClient = suwayomiClient
        super.init(viewControllers: viewControllers)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = String(localized: "Browse")
        navigationItem.rightBarButtonItems = [addButton]
    }
}

//
//extension BrowseViewController: UITableViewDataSource {
//
//    func numberOfSections(in tableView: UITableView) -> Int {
//        return 1
//    }
//
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return sources.count
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell = tableView.dequeueReusableCell(withIdentifier: BrowseTableViewCell.reuseIdentifier, for: indexPath) as! BrowseTableViewCell
//        let source = sources[indexPath.row]
//        cell.update(title: source.title, description: source.description, image: source.image)
//        return cell
//    }
//
//}
//
//extension BrowseViewController: UITableViewDelegate {
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let source = sources[indexPath.row]
//        let detailVC = BrowseDetailViewController(browseSource: source)
//        navigationController?.pushViewController(detailVC, animated: true)
//    }
//}
