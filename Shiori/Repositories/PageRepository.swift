//
//  PageRepository.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/11/26.
//

import Foundation

protocol PageRepository: AnyObject {
    func fetchChapterPages(chapterId: Int) async throws -> FetchChapterPagesPayload
}

class SuwayomiPageRepository: PageRepository {

    private let client: GraphQLClient

    init(client: GraphQLClient) {
        self.client = client
    }

    func fetchChapterPages(chapterId: Int) async throws -> FetchChapterPagesPayload {
        let response = try await client.send(
            query: Mutation.fetchChapterPages,
            variables: FetchChapterPagesVariables(input: .init(chapterId: chapterId)),
            as: FetchChapterPagesData.self
        )

        return response.fetchChapterPages
    }

}
