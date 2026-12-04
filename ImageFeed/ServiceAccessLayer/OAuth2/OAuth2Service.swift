import Foundation

final class OAuth2Service {
    static let shared = OAuth2Service()
    
    private init() { }
    
    private struct OAuthTokenResponseBody: Decodable {
        let accessToken: String

        enum CodingKeys: String, CodingKey {
            case accessToken = "access_token"
        }
    }

    private enum TokenRequestError: Error {
        case invalidRequest
        case invalidResponse
        case httpStatus(Int)
        case emptyResponse
        case emptyToken
    }

    func fetchAuthToken(
        _ code: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        let finish: (Result<String, Error>) -> Void = { result in
            DispatchQueue.main.async {
                completion(result)
            }
        }

        guard let request = makeOAuthTokenRequest(code: code) else {
            finish(.failure(TokenRequestError.invalidRequest))
            return
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Token request network error: \((error as NSError).code)")
                finish(.failure(error))
                return
            }

            guard let response = response as? HTTPURLResponse else {
                print("Invalid token response")
                finish(.failure(TokenRequestError.invalidResponse))
                return
            }

            guard (200..<300).contains(response.statusCode) else {
                print("Token request failed with HTTP status \(response.statusCode)")
                finish(.failure(TokenRequestError.httpStatus(response.statusCode)))
                return
            }

            guard let data = data, !data.isEmpty else {
                print("Empty token response")
                finish(.failure(TokenRequestError.emptyResponse))
                return
            }

            do {
                let body = try JSONDecoder().decode(OAuthTokenResponseBody.self, from: data)

                guard !body.accessToken.isEmpty else {
                    print("Empty access token")
                    finish(.failure(TokenRequestError.emptyToken))
                    return
                }

                finish(.success(body.accessToken))
            } catch {
                print("Failed to decode token response: \(error)")
                finish(.failure(error))
            }
        }

        task.resume()
    }

    private func makeOAuthTokenRequest(code: String) -> URLRequest? {
        guard var urlComponents = URLComponents(string: "https://unsplash.com/oauth/token") else {
            print("Failed to create token URLComponents")
            return nil
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "client_id", value: Constants.accessKey),
            URLQueryItem(name: "client_secret", value: Constants.secretKey),
            URLQueryItem(name: "redirect_uri", value: Constants.redirectURI),
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "grant_type", value: "authorization_code")
        ]

        guard let url = urlComponents.url else {
            print("Failed to create token URL")
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        return request
    }
}

