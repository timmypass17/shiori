//
//  SegmentedPageViewController.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/8/26.
//

import UIKit

class SegmentedPageViewController: UIViewController {

    private let pages: [UIViewController]
    private let segmentedControl: UISegmentedControl

    private let pageViewController = UIPageViewController(
        transitionStyle: .scroll,
        navigationOrientation: .horizontal
    )

    private var currentIndex = 0

    init(viewControllers: [UIViewController]) {
        self.pages = viewControllers
        self.segmentedControl = UISegmentedControl(items: viewControllers.map { $0.title ?? "" })
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        configureSegmentedControl()
        configurePageViewController()
    }
    private func configureSegmentedControl() {
        segmentedControl.selectedSegmentIndex = 0

        segmentedControl.setTitleTextAttributes(
            [.font: UIFont.systemFont(ofSize: 16, weight: .medium)],
            for: .normal
        )

        segmentedControl.setTitleTextAttributes(
            [.font: UIFont.systemFont(ofSize: 16, weight: .semibold)],
            for: .selected
        )

        segmentedControl.addTarget(
            self,
            action: #selector(tabChanged(_:)),
            for: .valueChanged
        )

        //        navigationItem.titleView = segmentedControl
        view.addSubview(segmentedControl)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor,constant: 8),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor,constant: -16),
            segmentedControl.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    private func configurePageViewController() {
        pageViewController.dataSource = self
        pageViewController.delegate = self

        addChild(pageViewController)

        view.addSubview(pageViewController.view)

        pageViewController.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            pageViewController.view.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 8),
            pageViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            pageViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageViewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        pageViewController.didMove(toParent: self)

        pageViewController.setViewControllers(
            [pages[0]],
            direction: .forward,
            animated: false
        )
    }

    @objc private func tabChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex

        guard pages.indices.contains(index) else {
            return
        }

        let direction: UIPageViewController.NavigationDirection = index >= currentIndex ? .forward : .reverse

        pageViewController.setViewControllers(
            [pages[index]],
            direction: direction,
            animated: true
        ) { [weak self] finished in
            if finished {
                self?.currentIndex = index
            }
        }
    }

    private func index(of viewController: UIViewController) -> Int? {
        pages.firstIndex { $0 === viewController }
    }
}

extension SegmentedPageViewController: UIPageViewControllerDataSource {

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {

        guard let index = index(of: viewController),
              index > 0 else {
            return nil
        }

        return pages[index - 1]
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {

        guard let index = index(of: viewController),
              index < pages.count - 1 else {
            return nil
        }

        return pages[index + 1]
    }
}

extension SegmentedPageViewController: UIPageViewControllerDelegate {

    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard completed,
              let visibleViewController = pageViewController.viewControllers?.first,
              let index = index(of: visibleViewController) else {
            return
        }

        currentIndex = index
        segmentedControl.selectedSegmentIndex = index
    }
}
