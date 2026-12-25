//
//  CellController.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import UIKit

public struct CellController {
    
    let datasource: UITableViewDataSource
    let delegate: UITableViewDelegate?
    let datasourcePrefetching: UITableViewDataSourcePrefetching?
    
    public init(_ datasource: UITableViewDataSource & UITableViewDelegate & UITableViewDataSourcePrefetching) {
        self.datasource = datasource
        self.delegate = datasource
        self.datasourcePrefetching = datasource
    }
    
    public init(_ datasource: UITableViewDataSource) {
        self.datasource = datasource
        self.delegate = nil
        self.datasourcePrefetching = nil
    }
    
}
