//
//  AppRouter.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Concrete router owning the navigation path and the presented sheet.
//

import Observation

@Observable
final class AppRouter: Routing {
    var path: [Route] = []
    var sheet: Sheet?

    func push(_ route: Route) { path.append(route) }
    func pop() { _ = path.popLast() }
    func present(_ sheet: Sheet) { self.sheet = sheet }
    func dismissSheet() { sheet = nil }
}
