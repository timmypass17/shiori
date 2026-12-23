//
//  SuwayomiClient.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/6/26.
//

import Foundation

// 1. Extension store
// - A collection of extension packages that users can browse and install. (e.g. Keiyoushi)
// - Provides a catalog of available extensions.
// 2. Extension
// - An installable software package containing code that allows apps to communicate with a particular manga website or service. (e.g. MangaDex, WeebCentral)
// - Handles website communication, manga searching, metadata retrieval, and chapter retrieval.
// 3. Source
// - A specific manga provider exposed by an installed extension. It represents the source that users select to browse and search for manga. (e.g. MangaDex English, MangaDex Japanese.)
// - Provides access to manga from a particular provider and language.

final class SuwayomiClient {
    let extensionStoreRepository: ExtensionStoreRepository
    let extensionRepository: ExtensionRepository
    let sourceRepository: SourceRepository
    let mangaRepository: MangaRepository
    let pageRespository: PageRepository

    static let serverHost = Bundle.main.object(forInfoDictionaryKey: "SUWAYOMI_SERVER_HOST") as! String
    static let serverPort = Bundle.main.object(forInfoDictionaryKey: "SUWAYOMI_SERVER_PORT") as! String

    static let baseUrl: String = {
        return "http://\(serverHost):\(serverPort)"
    }()

    init(endpoint: URL) {
        let graphQLClient = GraphQLClient(endpoint: endpoint)

        self.extensionStoreRepository = SuwayomiExtensionStoreRepository(client: graphQLClient)
        self.extensionRepository = SuwayomiExtensionRepository(client: graphQLClient)
        self.sourceRepository = SuwayomiSourceRepository(client: graphQLClient)
        self.mangaRepository = SuwayomiMangaRepository(client: graphQLClient)
        self.pageRespository = SuwayomiPageRepository(client: graphQLClient)
    }

    func addExtensionStore(indexUrl: String) async throws -> ExtensionStoreType {
        return try await extensionStoreRepository.addExtensionStore(indexUrl: indexUrl)
    }

    func getExtensionStores() async throws -> [ExtensionStoreType] {
        return try await extensionStoreRepository.getExtensionStores()
    }

    func removeExtensionStore(indexUrl: String) async throws -> ExtensionStoreType {
        return try await extensionStoreRepository.removeExtensionStore(indexUrl: indexUrl)
    }

    func getExtensions() async throws -> [ExtensionType] {
        return try await extensionRepository.getExtensions()
    }

    func fetchExtensions() async throws -> [ExtensionType] {
        return try await extensionRepository.fetchExtensions()
    }

    func installExtension(pkgName: String) async throws -> ExtensionType {
        return try await extensionRepository.installExtension(pkgName: pkgName)
    }

    func getSources() async throws -> [SourceType] {
        return try await sourceRepository.getSources()
    }

    func fetchSourceManga(source: String, type: FetchSourceMangaType, query: String?, page: Int) async throws -> FetchSourceMangaPayload {
        return try await mangaRepository.fetchSourceManga(source: source, type: type, query: query, page: page)
    }

    func fetchMangaAndChapters(id: Int, fetchManga: Bool, fetchChapters: Bool) async throws -> FetchMangaAndChaptersPayload {
        return try await mangaRepository.fetchMangaAndChapters(id: id, fetchManga: fetchManga, fetchChapters: fetchChapters)
    }

    func getManga(id: Int) async throws -> MangaType {
        return try await mangaRepository.getManga(id: id)
    }

    func fetchChapterPages(chapterId: Int) async throws -> FetchChapterPagesPayload {
        return try await pageRespository.fetchChapterPages(chapterId: chapterId)
    }

    func getMangas(first: Int, after: String?, condition: MangaConditionInput?, filter: MangaFilterInput?, order: [MangaOrderInput]?) async throws -> GetLibraryMangasData {
        return try await mangaRepository.getMangas(first: first, after: after, condition: condition, filter: filter, order: order)
    }

    func updateManga(id: Int, inLibrary: Bool) async throws -> MangaSummary {
        return try await mangaRepository.updateManga(id: id, inLibrary: inLibrary)
    }
}
