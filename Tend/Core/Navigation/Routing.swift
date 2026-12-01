//
//  Routing.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Navigation seam view models depend on.
//

import Foundation

protocol Routing: AnyObject {
    func push(_ route: Route)
    func pop()
    func present(_ sheet: Sheet)
    func dismissSheet()
}
