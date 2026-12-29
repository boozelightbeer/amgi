//
//  CardRenderingService.swift
//  AnkiServices
//
//  Created by Vladimir Gusev on 01.04.2026.
//

import AnkiBackend
import AnkiProtoBridge
public import AnkiKit
public import Dependencies
import DependenciesMacros

@DependencyClient
public struct CardRenderingService: Sendable {
    public var renderCard: @Sendable (_ cardId: CardID) throws -> RenderedCard
    public var getEmptyCardsReport: @Sendable () throws -> EmptyCardsReport

    /// Renders a card template that has not yet been saved (uncommitted),
    /// using the provided notetype, template index, and sample field values.
    /// Returns a `RenderedCard` with front and back HTML; CSS is in `cardCSS`.
    public var renderUncommittedCard: @Sendable (
        _ notetype: Notetype,
        _ cardOrdinal: Int,
        _ sampleFields: [String]
    ) throws -> RenderedCard

    /// Compares the expected answer text against the user-provided typed answer
    /// and returns colored diff HTML (correct chars green, incorrect red).
    /// `combining` controls Unicode combining-character handling.
    public var compareAnswer: @Sendable (
        _ expected: String,
        _ provided: String,
        _ combining: Bool
    ) throws -> String

    /// Extracts the expected text for a cloze typed-answer at the given ordinal.
    public var extractClozeForTyping: @Sendable (
        _ text: String,
        _ ordinal: UInt32
    ) throws -> String

    /// Extracts LaTeX snippets from card text via the backend renderer.
    public var extractLatex: @Sendable (
        _ text: String,
        _ svg: Bool,
        _ expandClozes: Bool
    ) throws -> ExtractedLatexResult

    /// Renders markdown text to HTML via the backend renderer.
    public var renderMarkdown: @Sendable (
        _ markdown: String,
        _ sanitize: Bool
    ) throws -> String

    /// Lists TTS voices reported by the backend renderer.
    public var allTtsVoices: @Sendable (_ validate: Bool) throws -> [TtsVoice]
}

extension CardRenderingService: DependencyKey {
    public static let liveValue: Self = {
        @Dependency(\.ankiBackend) var backend
        return Self(
            renderCard: { cardId in
                try backend.invoke(.renderExistingCard(cardId: cardId))
            },
            getEmptyCardsReport: {
                try backend.invoke(.getEmptyCardsReport)
            },
            renderUncommittedCard: { notetype, cardOrdinal, sampleFields in
                guard notetype.templates.indices.contains(cardOrdinal) else {
                    return RenderedCard(frontHTML: "", backHTML: "", cardCSS: "")
                }
                let template = notetype.templates[cardOrdinal]
                return try backend.invoke(.renderUncommittedCard(
                    notetypeId: notetype.id,
                    template: template,
                    cardOrd: UInt32(clamping: template.ord ?? 0),
                    sampleFields: sampleFields
                ))
            },
            compareAnswer: { expected, provided, combining in
                try backend.invoke(.compareAnswer(expected: expected, provided: provided, combining: combining))
            },
            extractClozeForTyping: { text, ordinal in
                try backend.invoke(.extractClozeForTyping(text: text, ordinal: ordinal))
            },
            extractLatex: { text, svg, expandClozes in
                try backend.invoke(.extractLatex(text: text, svg: svg, expandClozes: expandClozes))
            },
            renderMarkdown: { markdown, sanitize in
                try backend.invoke(.renderMarkdown(markdown, sanitize: sanitize))
            },
            allTtsVoices: { validate in
                try backend.invoke(.allTtsVoices(validate: validate))
            }
        )
    }()
}

extension CardRenderingService: TestDependencyKey {
    public static let testValue = CardRenderingService()
}

extension DependencyValues {
    public var cardRenderingService: CardRenderingService {
        get { self[CardRenderingService.self] }
        set { self[CardRenderingService.self] = newValue }
    }
}
