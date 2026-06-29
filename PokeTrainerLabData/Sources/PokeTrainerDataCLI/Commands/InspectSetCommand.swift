import Foundation
import GRDB
import PokeTrainerLabDomain

struct InspectSetCommand {
    func run(databasePath: String, setCode: String, language: CardLanguage) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        let snapshot = try await DataQualitySnapshot.load(
            from: database,
            scope: .set(code: setCode, language: language.identifier)
        )
        guard let set = snapshot.sets.first else {
            print("Set not found: \(setCode) / \(language.identifier)")
            return .runtimeError
        }

        print("set code: \(set.code)")
        print("language: \(set.language)")
        print("set name: \(set.name)")
        print("cards count: \(snapshot.cards.count)")
        print("")
        print("first 20 cards:")
        for card in snapshot.cards.prefix(20) {
            let rarity = card.rarity.map { " rarity=\($0)" } ?? ""
            print(
                "- \(card.name) variantID=\(card.variantID) functionalCardID=\(card.functionalCardID) " +
                "deckLimitID=\(card.deckLimitID) collectorNumber=\(card.collectorNumber) " +
                "cardType=\(card.cardType)\(rarity)"
            )
        }
        print("")
        print("cardType counts:")
        let counts = Dictionary(grouping: snapshot.cards, by: \.cardType).mapValues(\.count)
        for key in counts.keys.sorted() {
            print("- \(key): \(counts[key] ?? 0)")
        }
        print("cards without image: \(snapshot.cards.filter { $0.imageFront?.isEmpty != false }.count)")
        return .success
    }
}
