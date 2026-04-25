//
//  resvoryApp.swift
//  resvory
//
//  Created by Abdur Rachman Wahed on 15/03/26.
//

import SwiftUI
import SwiftData
import ComposableArchitecture

@main
struct resvoryApp: App {
    let container = DatabaseClientContainer.shared

    init() {
        AppFont.registerFonts()
        configureAppearance()
    }

    /// Force UIKit text input appearances to use dark text,
    /// preventing invisible text on iOS 26's glass-style fields.
    private func configureAppearance() {
        let darkColor = UIColor(red: 28/255, green: 28/255, blue: 30/255, alpha: 1) // resvoryDark
        let tintColor = UIColor(red: 1.0, green: 107/255, blue: 53/255, alpha: 1) // resvoryOrange

        UITextField.appearance().textColor = darkColor
        UITextField.appearance().tintColor = tintColor
        UITextView.appearance().textColor = darkColor
        UITextView.appearance().tintColor = tintColor

        // Force placeholder color
        let textFieldAppearance = UITextField.appearance()
        textFieldAppearance.defaultTextAttributes[.foregroundColor] = darkColor

        // Override navigation bar for consistency
        UINavigationBar.appearance().tintColor = tintColor
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                store: Store(initialState: AppReducer.State()) {
                    AppReducer()
                }
            )
            .task {
                #if DEBUG
                AppFont.printRegisteredFonts()
                #endif
                do {
                    try await DatabaseClient.liveValue.seedDefaultIngredients()
                } catch {
                    print("Failed to seed default ingredients: \(error)")
                }
            }
        }
        .modelContainer(container)
    }
}
