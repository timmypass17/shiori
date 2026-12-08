//
//  ExtensionStoreRepository.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/6/26.
//

import Foundation

// TODO: ADD removeExtensionStore
// Add extension store upload UI

protocol ExtensionStoreRepository: AnyObject {
    func addExtensionStore(indexUrl: String) async throws -> ExtensionStoreType
    func getExtensionStores() async throws -> [ExtensionStoreType]
    func removeExtensionStore(indexUrl: String) async throws -> ExtensionStoreType
}

class SuwayomiExtensionStoreRepository: ExtensionStoreRepository {

    private let client: GraphQLClient

    init(client: GraphQLClient) {
        self.client = client
    }

    func addExtensionStore(indexUrl: String) async throws -> ExtensionStoreType {
        let response = try await client.send(
            query: Mutation.addExtensionStore,
            variables: AddExtensionStoreVariables(
                input: .init(indexUrl: indexUrl)
            ),
            as: AddExtensionStoreData.self
        )

        return response.addExtensionStore.extensionStore
    }

    func getExtensionStores() async throws -> [ExtensionStoreType] {
        let response = try await client.send(
            query: Query.extensionStores,
            variables: [:] as! [String: String],
            as: ExtensionStoreData.self
        )

        return response.extensionStores.nodes
    }

    // return could be null if store wasn't in list
    func removeExtensionStore(indexUrl: String) async throws -> ExtensionStoreType {
        let response = try await client.send(
            query: Mutation.removeExtensionStore,
            variables: RemoveExtensionStoreVariables(input: .init(indexUrl: indexUrl)),
            as: RemoveExtensionStoreData.self
        )

        return response.removeExtensionStore.extensionStore
    }
}
