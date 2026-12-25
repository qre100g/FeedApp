//
//  CellController.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import UIKit

public struct CellController {
    let id: AnyHashable
    let datasource: UITableViewDataSource
    let delegate: UITableViewDelegate?
    let datasourcePrefetching: UITableViewDataSourcePrefetching?
    
    public init(id: AnyHashable, _ datasource: UITableViewDataSource & UITableViewDelegate & UITableViewDataSourcePrefetching) {
        self.id = id
        self.datasource = datasource
        self.delegate = datasource
        self.datasourcePrefetching = datasource
    }
    
    public init(id: AnyHashable, _ datasource: UITableViewDataSource) {
        self.id = id
        self.datasource = datasource
        self.delegate = nil
        self.datasourcePrefetching = nil
    }
}

extension CellController: Equatable {
    public static func == (lhs: borrowing CellController, rhs: borrowing CellController) -> Bool {
        lhs.id == rhs.id
    }
}

extension CellController: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
