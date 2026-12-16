//
//  MainTabBarController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import UIKit

class MainTabBarController: UITabBarController {

    let suwayomiClient: SuwayomiClient

    init() {
        let serverHost = Bundle.main.object(forInfoDictionaryKey: "SUWAYOMI_SERVER_HOST") as! String
        let serverPort = Bundle.main.object(forInfoDictionaryKey: "SUWAYOMI_SERVER_PORT") as! String
        suwayomiClient = SuwayomiClient(endpoint: URL(string: "http://\(serverHost):\(serverPort)/api/graphql/")!)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }

    private func setupTabs() {
        let libraryVC = MangaLibraryViewController(suwayomiClient: suwayomiClient)

        let browseVC = BrowseViewController(
            suwayomiClient: suwayomiClient,
            viewControllers: [
                SourcesViewController(suwayomiClient: suwayomiClient),
                ExtensionsViewController(suwayomiClient: suwayomiClient)
            ]
        )

        let libraryNav = UINavigationController(rootViewController: libraryVC)
        let browseNav = UINavigationController(rootViewController: browseVC)

        libraryNav.tabBarItem = UITabBarItem(
            title: String(localized: "Library"),
            image: UIImage(systemName: "books.vertical"),
            selectedImage: UIImage(systemName: "books.vertical.fill")
        )
        
        browseNav.tabBarItem = UITabBarItem(
            title: String(localized: "Browse"),
            image: UIImage(systemName: "safari"),
            selectedImage: UIImage(systemName: "safari.fill")
        )
        
        viewControllers = [libraryNav, browseNav]
    }
}
