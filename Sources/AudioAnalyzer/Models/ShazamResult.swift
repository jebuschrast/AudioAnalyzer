import Foundation
import ShazamKit

struct ShazamResult: Identifiable {
    let id = UUID()
    let title: String
    let artist: String
    let albumArt: URL?
    let genres: [String]
    let appleMusicURL: URL?
    let shazamURL: URL?

    init(from mediaItem: SHMatchedMediaItem) {
        self.title = mediaItem.title ?? "Unknown Title"
        self.artist = mediaItem.artist ?? "Unknown Artist"
        self.albumArt = mediaItem.artworkURL
        self.genres = mediaItem.genres
        self.appleMusicURL = mediaItem.appleMusicURL
        self.shazamURL = mediaItem.shazamURL
    }
}
