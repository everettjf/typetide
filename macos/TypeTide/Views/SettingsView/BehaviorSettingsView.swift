//
//  BehaviorSettingsView.swift
//  TypeTide
//
//  触发与改写行为设置。
//

import SwiftUI

struct BehaviorSettingsView: View {
    @AppStorage(AppSettings.Keys.selectionTrigger) private var selectionRaw = SelectionTrigger.none.rawValue
    @AppStorage(AppSettings.Keys.rewritePreview) private var rewritePreview = false
    @AppStorage(AppSettings.Keys.outputTone) private var outputToneRaw = AppSettings.outputTone.rawValue
    @AppStorage(AppSettings.Keys.outputLength) private var outputLengthRaw = OutputLength.concise.rawValue

    var body: some View {
        Form {
            Section {
                Picker("After selecting text", selection: $selectionRaw) {
                    ForEach(SelectionTrigger.allCases) { t in
                        Text(t.displayName).tag(t.rawValue)
                    }
                }
                .onChange(of: selectionRaw) { _, _ in
                    TriggerController.shared.applyEnabledState()
                }
                SettingsNote(text: "“Show floating icon” pops a small button next to your selection; “Auto-translate” shows the translation immediately. The shortcut always works regardless.")

            } header: {
                SettingsSectionHeader(symbol: "text.viewfinder", color: .blue,
                                      title: "Selection translation", subtitle: "Choose what happens after selecting text")
            }

            Section {
                Picker("Make it", selection: $outputLengthRaw) {
                    ForEach(OutputLength.allCases) { length in
                        Text(length.displayName).tag(length.rawValue)
                    }
                }
                Picker("Make it sound", selection: $outputToneRaw) {
                    ForEach(OutputTone.allCases) { tone in
                        Text(tone.displayName).tag(tone.rawValue)
                    }
                }
                SettingsNote(text: "Tone and length apply to translations and both rewrite shortcuts.")
            } header: {
                SettingsSectionHeader(symbol: "text.quote", color: .purple,
                                      title: "Tone and length", subtitle: "Applied to all generated text")
            }

            Section {
                Toggle(isOn: $rewritePreview) {
                    SettingsLabel(symbol: "eye.fill", color: .teal, title: "Preview before replacing")
                }
                SettingsNote(text: rewritePreview
                             ? "Rewrites show the result in a popup; click Replace to apply."
                             : "Rewrites replace the text in place immediately (undo with ⌘Z).")
            } header: {
                SettingsSectionHeader(symbol: "pencil.and.outline", color: .purple,
                                      title: "Rewrite & replace", subtitle: "Control preview before applying")
            }
        }
        .settingsPage("Behavior")
    }
}
