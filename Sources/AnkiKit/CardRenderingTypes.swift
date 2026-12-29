//
//  CardRenderingTypes.swift
//  AnkiKit
//

/// One LaTeX snippet extracted by the backend renderer.
public struct ExtractedLatex: Sendable, Equatable {
    public let filename: String
    public let latexBody: String

    public init(filename: String, latexBody: String) {
        self.filename = filename
        self.latexBody = latexBody
    }
}

/// Output of `CardRenderingService.extractLatex`.
public struct ExtractedLatexResult: Sendable, Equatable {
    public let text: String
    public let latex: [ExtractedLatex]

    public init(text: String, latex: [ExtractedLatex]) {
        self.text = text
        self.latex = latex
    }
}

/// A TTS voice reported by the backend renderer.
public struct TtsVoice: Sendable, Equatable {
    public let id: String
    public let name: String
    public let language: String
    public let available: Bool?

    public init(id: String, name: String, language: String, available: Bool? = nil) {
        self.id = id
        self.name = name
        self.language = language
        self.available = available
    }
}
