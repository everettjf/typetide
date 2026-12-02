//
//  TranslationProvider.swift
//  TypeTide
//
//  翻译后端抽象：所有 provider 输出流式增量文本。
//

import Foundation

enum TranslationError: LocalizedError {
    case notConfigured(String)
    case network(String)
    case empty

    var errorDescription: String? {
        switch self {
        case .notConfigured(let m): return m
        case .network(let m): return m
        case .empty: return "Empty translation"
        }
    }

    var category: String {
        switch self {
        case .notConfigured: return "configuration"
        case .empty: return "emptyResponse"
        case .network(let message):
            let lower = message.lowercased()
            if lower.contains("timed out") || lower.contains("timeout") { return "timeout" }
            if lower.contains("http 401") || lower.contains("http 403") || lower.contains("unauthorized") {
                return "authentication"
            }
            if lower.contains("could not connect") || lower.contains("cannot connect") ||
                lower.contains("network connection") || lower.contains("not connected") {
                return "connectivity"
            }
            return "provider"
        }
    }
}

enum TranslationOperation: String {
    case translate
    case rewrite
}

/// 一次翻译或同语言改写请求
struct TranslationRequest {
    let text: String
    /// 源语言；nil 表示让模型自动判断
    let source: Language?
    let target: Language
    var operation: TranslationOperation = .translate
    var tone: OutputTone = .professional
    var length: OutputLength = .concise
}

protocol TranslationProvider {
    var id: String { get }
    /// 返回译文增量（流式）。调用方负责拼接。
    func stream(_ request: TranslationRequest) -> AsyncThrowingStream<String, Error>
}

/// 统一的提示词构造，供翻译和同语言改写共用。
enum TranslationPrompt {
    static func system(target: Language, source: Language?,
                       operation: TranslationOperation = .translate,
                       tone: OutputTone = .professional,
                       length: OutputLength = .concise) -> String {
        let from = source?.promptName ?? "the detected language"
        let task = operation == .rewrite
            ? "Rewrite the user's text in \(target.promptName) without translating it."
            : "Translate the user's text from \(from) into \(target.promptName)."
        return """
        You are a professional writing assistant. \(task) \(tone.instruction ?? "") \
        \(length.instruction) Preserve the original meaning and formatting. Output ONLY the result, with no quotes, explanations, or extra notes.
        """
    }

    /// 用于不支持 system role 的纯 generate 接口
    static func plain(_ text: String, target: Language, source: Language?,
                      operation: TranslationOperation = .translate,
                      tone: OutputTone = .professional,
                      length: OutputLength = .concise) -> String {
        let from = source?.promptName ?? "the source language"
        let task = operation == .rewrite
            ? "Rewrite the following text in \(target.promptName) without translating it."
            : "Translate the following text from \(from) to \(target.promptName)."
        return """
        \(task) \(tone.instruction ?? "") \(length.instruction) Only output the result, no explanation.

        \(text)
        """
    }
}
