//
//  SourceRepository.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/7/26.
//

import Foundation

protocol SourceRepository: AnyObject {
    func getSources() async throws -> [SourceType]
}

class SuwayomiSourceRepository: SourceRepository {

    private let client: GraphQLClient

    init(client: GraphQLClient) {
        self.client = client
    }

    func getSources() async throws -> [SourceType] {
        let response = try await client.send(
            query: Query.sources,
            variables: SourcesVariables(
                condition: .init(lang: "en")
            ),
            as: SourcesData.self
        )

        return response.sources.nodes
    }
}
