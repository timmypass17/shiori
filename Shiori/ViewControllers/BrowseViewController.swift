//
//  BrowseViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import UIKit

class BrowseViewController: UIViewController {

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()

    let sources: [BrowseSource] = [.local]

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = String(localized: "Browse")

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(BrowseTableViewCell.self, forCellReuseIdentifier: BrowseTableViewCell.reuseIdentifier)

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    
}

extension BrowseViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sources.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: BrowseTableViewCell.reuseIdentifier, for: indexPath) as! BrowseTableViewCell
        let source = sources[indexPath.row]
        cell.update(title: source.title, description: source.description, image: source.image)
        return cell
    }

}

extension BrowseViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let source = sources[indexPath.row]
        let detailVC = BrowseDetailViewController(browseSource: source)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}
