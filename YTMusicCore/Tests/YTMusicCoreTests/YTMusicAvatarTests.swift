import Foundation
import Testing
@testable import YTMusicCore

struct YTMusicAvatarTests {
    // Golden values: a profile's default avatar must not change between
    // launches, builds or platforms, so these are fixed, not recomputed.
    @Test func seededAvatarsAreFixed() {
        #expect(YTMusicAvatar.seeded("ytmusic") == YTMusicAvatar(shape: 6, color: 9, eyes: 0, mouth: 1, extra: 5, blush: false))
        #expect(YTMusicAvatar.seeded("8d1f2c4e-0b7a-4c55-9e36-5f0a2b1c9d77")
            == YTMusicAvatar(shape: 1, color: 9, eyes: 0, mouth: 0, extra: 2, blush: true))
        #expect(YTMusicAvatar.seeded("Ivor") == YTMusicAvatar(shape: 5, color: 4, eyes: 3, mouth: 1, extra: 5, blush: true))
        #expect(YTMusicAvatar.seeded("") == YTMusicAvatar(shape: 0, color: 10, eyes: 5, mouth: 4, extra: 5, blush: true))
    }

    @Test func sameSeedSameAvatar() {
        #expect(YTMusicAvatar.seeded("profile-1") == YTMusicAvatar.seeded("profile-1"))
    }

    @Test func differentSeedsDiffer() {
        let avatars = Set((0..<50).map { YTMusicAvatar.seeded("profile-\($0)") })
        // Fifty ids land on (nearly) fifty different faces, not one.
        #expect(avatars.count > 40)
        #expect(YTMusicAvatar.seeded("a") != YTMusicAvatar.seeded("b"))
    }

    @Test func randomStaysInRange() {
        var generator = SplitMix64(state: 42)
        for _ in 0..<500 {
            let avatar = YTMusicAvatar.random(using: &generator)
            #expect((0..<YTMusicAvatar.shapes).contains(avatar.shape))
            #expect((0..<YTMusicAvatar.colors).contains(avatar.color))
            #expect((0..<YTMusicAvatar.eyeStyles).contains(avatar.eyes))
            #expect((0..<YTMusicAvatar.mouths).contains(avatar.mouth))
            #expect((0..<YTMusicAvatar.extras).contains(avatar.extra))
        }
    }

    @Test func indicesPastTheEndWrap() {
        let avatar = YTMusicAvatar(shape: 10, color: 13, eyes: -1, mouth: 6, extra: 7, blush: false)
        #expect(avatar.shapeIndex == 1)
        #expect(avatar.colorIndex == 1)
        #expect(avatar.eyesIndex == 5)
        #expect(avatar.mouthIndex == 0)
        #expect(avatar.extraIndex == 1)
        #expect(avatar.colorway == YTMusicAvatar.colorways[1])
    }

    @Test func colorwaysMatchAndroid() {
        #expect(YTMusicAvatar.colors == 12)
        let peach = YTMusicAvatar.colorways[0]
        #expect(peach.fill == YTMusicAvatar.RGB(0xFFD8C2))
        #expect(abs(peach.fill.red - 1) < 0.0001)
        #expect(abs(peach.fill.blue - 194.0 / 255) < 0.0001)
        #expect(YTMusicAvatar.colorways[11].name == "Night")
    }

    @Test func roundTrips() throws {
        let avatar = YTMusicAvatar(shape: 3, color: 7, eyes: 2, mouth: 5, extra: 4, blush: true)
        let data = try JSONEncoder().encode(avatar)
        #expect(try JSONDecoder().decode(YTMusicAvatar.self, from: data) == avatar)
    }

    @Test func decodesPartialJSON() throws {
        let old = Data(#"{"shape": 2, "color": 5}"#.utf8)
        let avatar = try JSONDecoder().decode(YTMusicAvatar.self, from: old)
        #expect(avatar == YTMusicAvatar(shape: 2, color: 5, eyes: 0, mouth: 0, extra: 0, blush: false))
        #expect(try JSONDecoder().decode(YTMusicAvatar.self, from: Data("{}".utf8)) == YTMusicAvatar())
    }

    @Test func decodesUnknownKeysAndFutureIndices() throws {
        let newer = Data(#"{"shape": 14, "color": 30, "eyes": 1, "mouth": 2, "extra": 9, "blush": true, "hat": 3}"#.utf8)
        let avatar = try JSONDecoder().decode(YTMusicAvatar.self, from: newer)
        #expect(avatar.shape == 14)
        #expect(avatar.shapeIndex == 5)
        #expect(avatar.colorIndex == 6)
    }
}
