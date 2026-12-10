//
//  MangaRepositories.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/7/26.
//

import Foundation

protocol MangaRepository: AnyObject {
    func fetchSourceManga(source: String, type: FetchSourceMangaType, page: Int) async throws -> FetchSourceMangaPayload
    func fetchMangaAndChapters(id: Int, fetchManga: Bool, fetchChapters: Bool) async throws -> FetchMangaAndChaptersPayload
    // explicitly fetches updated information from the manga source through its installed extension.
//    manga
    // retrieves an existing manga record. if the manga hasn't been initialized yet, Suwayomi automatically fetches its details from the source during initialization. It does not fetch the chapter list as part of that initialization.
    func getManga(id: Int) async throws -> MangaType
}

class SuwayomiMangaRepository: MangaRepository {

    private let client: GraphQLClient

    init(client: GraphQLClient) {
        self.client = client
    }

    // source is source's id
    func fetchSourceManga(source: String, type: FetchSourceMangaType, page: Int) async throws -> FetchSourceMangaPayload {
        let response = try await client.send(
            query: Mutation.fetchSourceManga,
            variables: FetchSourceMangaVariables(input: .init(source: source, type: type, page: page)),
            as: FetchSourceMangaData.self
        )

        return response.fetchSourceManga
    }

    func fetchMangaAndChapters(id: Int, fetchManga: Bool, fetchChapters: Bool) async throws -> FetchMangaAndChaptersPayload {
        let response = try await client.send(
            query: Mutation.fetchMangaAndChapters,
            variables: FetchMangaAndChaptersVariables(input: .init(id: id, fetchManga: fetchManga, fetchChapters: fetchChapters)),
            as: FetchMangaAndChapterData.self
        )

        return response.fetchMangaAndChapters
    }

    func getManga(id: Int) async throws -> MangaType {
        let response = try await client.send(
            query: Query.manga,
            variables: MangaVariables(id: id),
            as: MangaData.self
        )

        return response.manga
    }
}
