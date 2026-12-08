//
//  GraphQLClient.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/6/26.
//

import Foundation

struct GraphQLRequest<Variables: Encodable>: Encodable {
    let query: String
    let variables: Variables
}

struct GraphQLResponse<Data: Decodable>: Decodable {
    let data: Data?
    let errors: [GraphQLError]?
}

struct GraphQLError: Decodable {
    let message: String
}

enum GraphQLClientError: Error, LocalizedError {
    case invalidResponse
    case httpError(Int)
    case graphQLError([String])
    case missingData

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid HTTP response."

        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"

        case .graphQLError(let messages):
            return messages.joined(separator: "\n")

        case .missingData:
            return "GraphQL response did not contain data."
        }
    }
}

final class GraphQLClient {

    private let endpoint: URL

    init(endpoint: URL) {
        self.endpoint = endpoint
    }

    func send<Variables: Encodable, ResultData: Decodable>(
        query: String,
        variables: Variables,
        as resultType: ResultData.Type
    ) async throws -> ResultData {

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"

        // Content-Type: Tells server what content format (e.g. JSON) is sent in request body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Accept: Tells server what content format (e.g. JSON) the client understands
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let body = GraphQLRequest(
            query: query,
            variables: variables
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GraphQLClientError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw GraphQLClientError.httpError(httpResponse.statusCode)
        }

        let result = try JSONDecoder().decode(GraphQLResponse<ResultData>.self,from: data)

        if let errors = result.errors, !errors.isEmpty {
            throw GraphQLClientError.graphQLError(errors.map(\.message))
        }

        guard let responseData = result.data else {
            throw GraphQLClientError.missingData
        }

        return responseData
    }
}
