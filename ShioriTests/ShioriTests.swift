//
//  ShioriTests.swift
//  ShioriTests
//
//  Created by Timmy Nguyen on 12/3/26.
//

import Testing
@testable import Shiori
import Foundation

// Have to create class because swift test uses struct and need to read bundle for serverHost, serverPost
// add secrets to ShioriTests/Info.plist and Secrets.xcconfig
final class BundleToken {}

struct ShioriTests {

    let suwayomiClient: SuwayomiClient

    init() {
        let serverHost = Bundle(for: BundleToken.self).infoDictionary?["SUWAYOMI_SERVER_HOST"] as! String
        let serverPort = Bundle(for: BundleToken.self).infoDictionary?["SUWAYOMI_SERVER_PORT"] as! String

        suwayomiClient = SuwayomiClient(endpoint: URL(string: "http://\(serverHost):\(serverPort)/api/graphql/")!)
    }

    @Test func getExtensionStoresTest() async throws {
        let stores: [ExtensionStoreType] = try await suwayomiClient.getExtensionStores()

        #expect(!stores.isEmpty)
        #expect(stores.contains { $0.name == "Keiyoushi"})
    }

    @Test func addExtensionStoreTest() async throws {
        let store: ExtensionStoreType = try await suwayomiClient.addExtensionStore(
            indexUrl: "https://github.com/keiyoushi/extensions/raw/repo/index.pb"
        )
        #expect(store.name == "Keiyoushi")
        #expect(store.indexUrl == "https://github.com/keiyoushi/extensions/raw/repo/index.pb")
    }

    @Test func fetchExtensionTest() async throws {
        let extensions: [ExtensionType] = try await suwayomiClient.fetchExtensions()
        #expect(!extensions.isEmpty)
        #expect(extensions.contains { $0.name == "Weeb Central"})
        print(extensions)
    }

    @Test func installExtensionTest() async throws {
        let `extension`: ExtensionType = try await suwayomiClient.installExtension(
            pkgName: "eu.kanade.tachiyomi.extension.all.mangadex"
        )
        #expect(`extension`.name == "MangaDex")
        #expect(`extension`.isInstalled == true)
    }

    @Test func getSourcesTest() async throws {
        let sources: [SourceType] = try await suwayomiClient.getSources()

        let source = try #require(sources.first { $0.name == "2131019126180322627" })
        #expect(source.name == "Weeb Central" )
    }

    @Test func fetchSourceMangaTest() async throws {
        let weebCentralSourceId = "2131019126180322627"

        let payload = try await suwayomiClient.fetchSourceManga(
            source: weebCentralSourceId,
            type: .popular,
            query: nil,
            page: 1
        )

        // Use try #require instead of ! to safely unwrap optionals without crashing the entire test suite
        let manga = try #require(payload.mangas.first { $0.id == 1 })
        #expect(manga.title == "One Piece")
    }

    @Test func fetchMangaAndChaptersTest() async throws {
        let payload = try await suwayomiClient.fetchMangaAndChapters(id: 1, fetchManga: true, fetchChapters: true)

        #expect(payload.manga.id == 1)
        #expect(payload.manga.title == "One Piece")
        #expect(!payload.chapters.isEmpty)
    }

    @Test func getMangaTest() async throws {
        let manga = try await suwayomiClient.getManga(id: 1)

        #expect(manga.id == 1)
        #expect(manga.title == "One Piece")
    }

    @Test func fetchChapterPagesTest() async throws {
        let payload = try await suwayomiClient.fetchChapterPages(chapterId: 3018)

        #expect(payload.chapter.id == 3018)
        #expect(payload.pages.count > 0)
    }

    @Test func getMangasTest() async throws {
        let response = try await suwayomiClient.getMangas(
            first: 10,
            after: nil,
            filter: .init(inLibrary: .init(equalTo: true)),
            order: [
                .init(
                    by: .in_library_at,
                    byType: .desc_nulls_last
                )
            ]
        )

        #expect(response.mangas.nodes.contains(where: { $0.title == "One Piece" }))
    }

    @Test func updateMangaTest() async throws {
        let response = try await suwayomiClient.updateManga(id: 1, inLibrary: true)

        #expect(response.title == "One Piece")
        #expect(response.inLibrary == true)
    }
}
