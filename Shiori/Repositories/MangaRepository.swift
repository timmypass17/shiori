//
//  MangaRepositories.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/7/26.
//

import Foundation

protocol MangaRepository: AnyObject {
    func fetchSourceManga(source: String, type: FetchSourceMangaType, query: String?, page: Int) async throws -> FetchSourceMangaPayload
    // note: fetchManga is deprecated, use fetchMangaAndChapters instead.
    func fetchMangaAndChapters(id: Int, fetchManga: Bool, fetchChapters: Bool) async throws -> FetchMangaAndChaptersPayload
    func getManga(id: Int) async throws -> MangaType

    // manga(id:) reads manga data already stored in Suwayomi
    // fetchMangaAndChapters asks Suwayomi to refresh data from the manga's source extension (if flag is true)
    func getMangas(first: Int, after: String?, condition: MangaConditionInput?, filter: MangaFilterInput?, order: [MangaOrderInput]?) async throws -> GetLibraryMangasData
    func updateManga(id: Int, inLibrary: Bool) async throws -> MangaSummary
}

class SuwayomiMangaRepository: MangaRepository {

    private let client: GraphQLClient

    init(client: GraphQLClient) {
        self.client = client
    }

    // source is source's id
    func fetchSourceManga(source: String, type: FetchSourceMangaType, query: String?, page: Int) async throws -> FetchSourceMangaPayload {
        let response = try await client.send(
            query: Mutation.fetchSourceManga,
            variables: FetchSourceMangaVariables(input: .init(source: source, type: type, query: query, page: page)),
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

    func getMangas(first: Int, after: String?, condition: MangaConditionInput?, filter: MangaFilterInput?, order: [MangaOrderInput]?) async throws -> GetLibraryMangasData {
        let response = try await client.send(
            query: Query.mangas,
            variables: GetLibraryMangasVariables(first: first, after: after, condition: condition, filter: filter, order: order),
            as: GetLibraryMangasData.self
        )

        return response
    }

    func updateManga(id: Int, inLibrary: Bool) async throws -> MangaSummary {
        let response = try await client.send(
            query: Mutation.updateManga,
            variables: UpdateMangaVariables(input: .init(id: id, patch: .init(inLibrary: inLibrary))),
            as: UpdateMangaData.self
        )

        return response.updateManga.manga
    }
}
