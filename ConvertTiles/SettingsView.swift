//
//  SettingsView.swift
//  ConvertTiles
//
//  Created by Jason Koehn on 2/15/23.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("ColorScheme") var colorScheme: String = "system"
    @AppStorage("pro") var pro: Bool = false
    @Environment var autoColorScheme: ColorScheme
    @Binding var haveAccentLines: Bool
    @Binding var accentColor: Color
    @State var showPaywallView: Bool = false
    
    @State private var showCodeAlert: Bool = false
    @State private var code: String = ""
    @AppStorage("FullUnlock") private var fullUnlock: Bool = false
    
    let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String
    let appBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as! String
    
    var body: some View {
        List {
            Section("Color Scheme") {
                ZStack {
                    Picker("", selection: $colorScheme) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                    .disabled(!pro)
                    .opacity(pro ? 1.0 : 0.5)
                    if !pro {
                        Button(action: {
                            showPaywallView.toggle()
                        }) {
                            Text("Pro")
                                .foregroundColor(.green)
                                .font(.system(size: 20))
                        }
                    }
                }
            }
            Section("Tile Accent Color") {
                Picker("", selection: $accentColor) {
                    Text("Red").tag(Color.red)
                    Text("Green").tag(Color.green)
                    Text("Blue").tag(Color.blue)
                    Text("Black").tag(Color.black)
                    Text("White").tag(Color.white)
                }
                .pickerStyle(.segmented)
                if pro {
                    ColorPicker("Tile Accent Color:", selection: $accentColor)
                    Toggle(isOn: $haveAccentLines) {
                        Text("Tile Accent Lines?")
                    }
                } else {
                    HStack {
                        Text("Tile Accent Color:")
                        Spacer()
                        Button(action: {
                            showPaywallView.toggle()
                        }) {
                            Text("Pro")
                                .foregroundColor(.green)
                                .font(.system(size: 20))
                        }
                    }
                    HStack {
                        Text("Tile Accent Lines?")
                        Spacer()
                        Button(action: {
                            showPaywallView.toggle()
                        }) {
                            Text("Pro")
                                .foregroundColor(.green)
                                .font(.system(size: 20))
                        }
                    }
                }
            }
            .onChange(of: accentColor) {
                UserDefaults.standard.set(encodeColor(color: accentColor), forKey: "accentColor")
            }
            if !pro {
                Section("Upgrade") {
                    Button(action: {
                        showPaywallView.toggle()
                    }) {
                        Text("Upgrade to Pro")
                            .foregroundColor(.green)
                            .font(.system(size: 20))
                    }
                }
            }
            Section {
                Text("This app is the work of one person. I don't sell display ads and will never track or sell your information. Instead I rely on purchases of the Pro version to support app development.")
                    .font(.system(size: 12))
                    .fontDesign(.serif)
            } footer: {
                HStack {
                    Spacer()
                    Text("Version \(appVersion)(\(appBuild))")
                        .fontDesign(.serif)
                        .onTapGesture(count: 3) {
                            showCodeAlert.toggle()
                        }
                }
            }
            
        }
        .navigationTitle("Settings")
        .toolbar {
            Button(action: {
                dismiss()
            }) {
                Text("Done")
                    .font(.system(size: 18))
            }
        }
        .preferredColorScheme(colorScheme == "system" ? autoColorScheme : (colorScheme == "dark" ? .dark : .light))
        .fullScreenCover(isPresented: $showPaywallView) {
            NavigationStack {
                PaywallView()
            }
        }
        .alert("Enter Unlock Code", isPresented: $showCodeAlert) {
            TextField("Enter code", text: $code)
            Button("OK") {
                if code == "C4T8P" {
                    fullUnlock = true
                    pro = true
                }
            }
        }
    }
}
