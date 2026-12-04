//
//  Networkable.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

protocol Networkable {
    func get(url: URL) async throws -> Data
}
