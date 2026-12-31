import Testing
@testable import ChoppedUI

@Suite struct ConversationTests {
    @Test func boldAndListsAreReadWithoutTheirMarks() {
        let words = RevealWord.split("Eat **two bowls** now.\n- rice\n- chicken", isComplete: true)
        #expect(words.map(\.text).joined() == "Eat two bowls now.\n•  rice\n•  chicken")
        #expect(words.filter(\.isStrong).map(\.text) == ["two ", "bowls"])
    }

    @Test func aWordWaitsUntilItIsWhole() {
        #expect(RevealWord.split("That leaves 1,3", isComplete: false).map(\.text) == ["That ", "leaves "])
        #expect(RevealWord.split("That leaves 1,3", isComplete: true).map(\.text) == ["That ", "leaves ", "1,3"])
    }

    @Test func wordsAlreadyShownNeverChange() {
        let reply = "**You're short** by 500 a day.\n\n- Add a *second* shake\n- Keep breakfast. That's **all** you need."
        let final = RevealWord.split(reply, isComplete: true)
        for length in 0...reply.count {
            let soFar = RevealWord.split(String(reply.prefix(length)), isComplete: false)
            for (early, late) in zip(soFar, final) {
                #expect(late.text.hasPrefix(early.text.trimmingCharacters(in: .whitespacesAndNewlines)) && late.isStrong == early.isStrong)
            }
        }
    }

    @Test func aLongReplyCatchesUp() {
        #expect(BlurInText.wordsAtOnce(waiting: 1) == 1)
        #expect(BlurInText.wordsAtOnce(waiting: 20) == 1)
        #expect(BlurInText.wordsAtOnce(waiting: 300) == 10)
    }

    @Test func drizzleFallsAndFades() {
        #expect((0..<10).map { Drizzle.opacity(firstBeat: 0, at: $0) }.map { ($0 * 100).rounded() } == [100, 82, 64, 46, 28, 10, 10, 10, 10, 10])
        #expect(Drizzle.opacity(firstBeat: 6, at: 16) == 1)
    }
}
