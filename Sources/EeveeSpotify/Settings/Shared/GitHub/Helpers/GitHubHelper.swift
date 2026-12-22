import Foundation

struct GitHubHelper {
    private let apiUrl = "https://api.github.com"
    private let decoder = JSONDecoder()
    
    static let shared = GitHubHelper()
    
    init() {
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    private func perform(_ path: String) async throws -> Data {
        let url = URL(string: "\(apiUrl)\(path)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return data
    }
    
    func getLatestRelease() async throws -> GitHubRelease {
        // Update checking disabled for rebrand - return a dummy release that matches current version
        return GitHubRelease(tagName: EeveeSpotify.version, name: EeveeSpotify.version)
    }
    
    func getUser(_ username: String) async throws -> GitHubUser {
        let data = try await perform("/users/\(username)")
        return try decoder.decode(GitHubUser.self, from: data)
    }
    
    func getContributors() async throws -> [GitHubUser] {
        let data = try await perform("/repos/\(EeveeSpotify.repoSlug)/contributors")
        return try decoder.decode([GitHubUser].self, from: data)
    }
    
    func getEeveeContributorSections() async throws -> [EeveeContributorSection] {
        let (data, _) = try await URLSession.shared.data(
            from: URL(
                string: "https://raw.githubusercontent.com/\(EeveeSpotify.repoSlug)/refs/heads/\(GeneratedConfig.branchName)/contributors.json"
            )!
        )
        return try decoder.decode([EeveeContributorSection].self, from: data)
    }
}
