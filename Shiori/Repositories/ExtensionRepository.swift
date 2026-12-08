//
//  ExtensionRepository.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/6/26.
//

import Foundation

protocol ExtensionRepository: AnyObject {
    func fetchExtensions() async throws -> [ExtensionType]
    func installExtension(pkgName: String) async throws -> ExtensionType
    func updateExtension(pkgName: String) async throws -> ExtensionType
    func uninstallExtension(pkgName: String) async throws -> ExtensionType
}

class SuwayomiExtensionRepository: ExtensionRepository {

    private let client: GraphQLClient

    init(client: GraphQLClient) {
        self.client = client
    }

    // Downloads the extension catalog from configured repositories and updates the extension records in the database
    func fetchExtensions() async throws -> [ExtensionType] {
        let variables: [String: String] = [:]

        let response = try await client.send(
            query: Mutation.fetchExtensions,
            variables: variables,
            as: FetchExtensionsData.self
        )

        return response.fetchExtensions.extensions
    }

    func installExtension(pkgName: String) async throws -> ExtensionType {
        try await performExtensionMutation(
            pkgName: pkgName,
            patch: .init(install: true)
        )
    }

    func updateExtension(pkgName: String) async throws -> ExtensionType {
        try await performExtensionMutation(
            pkgName: pkgName,
            patch: .init(update: true)
        )
    }

    func uninstallExtension(pkgName: String) async throws -> ExtensionType {
        try await performExtensionMutation(
            pkgName: pkgName,
            patch: .init(uninstall: true)
        )
    }

    private func performExtensionMutation(
        pkgName: String,
        patch: UpdateExtensionVariables.UpdateExtensionPatchInput
    ) async throws -> ExtensionType {

        let variables = UpdateExtensionVariables(
            input: .init(
                id: pkgName,
                patch: patch
            )
        )

        let response = try await client.send(
            query: Mutation.updateExtension,
            variables: variables,
            as: UpdateExtensionData.self
        )

        return response.updateExtension.extension
    }
}
