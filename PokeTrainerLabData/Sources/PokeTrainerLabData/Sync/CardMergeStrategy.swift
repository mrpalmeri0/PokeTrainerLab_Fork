import Foundation
import PokeTrainerLabDomain

public protocol CardMergeStrategy: Sendable {
    func merge(primary: PokemonCard, fallback: PokemonCard?) -> PokemonCard
}

public struct NoCardMergeStrategy: CardMergeStrategy {
    public init() {}

    public func merge(primary: PokemonCard, fallback: PokemonCard?) -> PokemonCard {
        primary
    }
}

public struct LocalizedFallbackCardMergeStrategy: CardMergeStrategy {
    public init() {}

    public func merge(primary: PokemonCard, fallback: PokemonCard?) -> PokemonCard {
        guard let fallback else { return primary }
        return PokemonCard(
            id: primary.id,
            identity: primary.identity,
            name: primary.name,
            cardType: primary.cardType,
            language: primary.language,
            setCode: primary.setCode,
            setAbbreviation: primary.setAbbreviation,
            setIcon: primary.setIcon,
            regulationMark: primary.regulationMark,
            collectorNumber: primary.collectorNumber,
            rarity: primary.rarity,
            foil: primary.foil,
            ruleIdentity: primary.ruleIdentity,
            sourceMetadata: primary.sourceMetadata,
            images: primary.images,
            pokemonDetails: primary.pokemonDetails ?? fallback.pokemonDetails,
            trainerDetails: primary.trainerDetails ?? fallback.trainerDetails,
            energyDetails: primary.energyDetails ?? fallback.energyDetails,
            rules: primary.rules.isEmpty && !fallback.rules.isEmpty ? fallback.rules : primary.rules
        )
    }
}
