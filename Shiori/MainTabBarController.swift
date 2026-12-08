//
//  MainTabBarController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }

    private func setupTabs() {
        let libraryVC = LibraryViewController()
        let browseVC = BrowseViewController()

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
