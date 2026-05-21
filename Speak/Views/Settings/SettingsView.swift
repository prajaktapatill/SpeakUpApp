import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(ProgressStore.self) private var store
    @State private var showResetAlert = false
    @State private var exportURL: URL?
    @State private var showShareSheet = false
    @State private var showImporter = false
    @State private var importStatus: ImportStatus?

    enum ImportStatus: Identifiable {
        case success(Int)
        case failure(String)
        var id: String {
            switch self {
            case .success(let n): return "ok-\(n)"
            case .failure(let m): return "err-\(m)"
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .foregroundStyle(Theme.w1)
                            .font(.title2)
                        TextField("Your name", text: Binding(
                            get: { store.userName },
                            set: { store.userName = $0; store.setOnboarded(name: $0) }
                        ))
                    }
                }

                Section("Progress") {
                    HStack {
                        Label("Exercises done", systemImage: "checkmark.circle")
                        Spacer()
                        Text("\(store.totalChecked) / \(store.totalExercises)")
                            .foregroundStyle(Theme.muted2)
                    }
                    HStack {
                        Label("Days completed (≥50%)", systemImage: "calendar.badge.checkmark")
                        Spacer()
                        Text("\(store.completedDaysCount) / 28")
                            .foregroundStyle(Theme.muted2)
                    }
                    HStack {
                        Label("Current streak", systemImage: "flame.fill")
                        Spacer()
                        Text("\(store.currentStreak) days")
                            .foregroundStyle(Theme.w1)
                    }
                    if let start = store.startDate {
                        HStack {
                            Label("Started", systemImage: "play.circle")
                            Spacer()
                            Text(start.formatted(date: .abbreviated, time: .omitted))
                                .foregroundStyle(Theme.muted2)
                        }
                    }
                }

                Section {
                    Button {
                        do {
                            exportURL = try SpeakBackup.writeToTempFile()
                            showShareSheet = true
                        } catch {
                            importStatus = .failure("Couldn't export: \(error.localizedDescription)")
                        }
                    } label: {
                        Label("Export progress (back up)", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        showImporter = true
                    } label: {
                        Label("Import progress (restore)", systemImage: "square.and.arrow.down")
                    }
                } header: {
                    Text("Manual backup")
                } footer: {
                    Text("Save a JSON file to Files / iCloud so your progress survives reinstalls. Import to restore.")
                }

                Section {
                    if let date = ProgressStore.lastAutoBackupDate {
                        HStack {
                            Label("Last auto-backup", systemImage: "checkmark.shield")
                                .foregroundStyle(Theme.w3)
                            Spacer()
                            Text(date.formatted(.relative(presentation: .named)))
                                .font(.speakCaption).foregroundStyle(.secondary)
                        }
                        Button {
                            if store.restoreFromAutoBackup() {
                                importStatus = .success(store.totalChecked)
                            } else {
                                importStatus = .failure("Couldn't read the auto-backup file.")
                            }
                        } label: {
                            Label("Restore from auto-backup", systemImage: "arrow.uturn.backward")
                        }
                    } else {
                        Text("Auto-backup not yet created. Check off something to trigger one.")
                            .font(.speakCaption).foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Auto-backup")
                } footer: {
                    Text("A JSON snapshot is saved every time progress changes. Lives inside the app and survives every Xcode reinstall.")
                }

                Section {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Label("Reset all progress", systemImage: "arrow.counterclockwise")
                    }
                }

                Section("About") {
                    HStack { Text("Version"); Spacer(); Text("1.0").foregroundStyle(.secondary) }
                    Text("SpeakUp'P! — Speaker mastery in 28 days. From comfortable to compelling.")
                        .font(.speakCaption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("More")
            .alert("Reset all progress?", isPresented: $showResetAlert) {
                Button("Reset", role: .destructive) { store.resetAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will uncheck every exercise. This can't be undone.")
            }
            .sheet(isPresented: $showShareSheet, onDismiss: { exportURL = nil }) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json, .data],
                allowsMultipleSelection: false
            ) { result in
                handleImportResult(result)
            }
            .alert(item: $importStatus) { status in
                switch status {
                case .success(let count):
                    return Alert(
                        title: Text("Restored ✓"),
                        message: Text("Re-loaded \(count) items. Pull to refresh if anything looks stale."),
                        dismissButton: .default(Text("OK"))
                    )
                case .failure(let msg):
                    return Alert(
                        title: Text("Couldn't import"),
                        message: Text(msg),
                        dismissButton: .default(Text("OK"))
                    )
                }
            }
        }
    }

    private func handleImportResult(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let needsRelease = url.startAccessingSecurityScopedResource()
            defer { if needsRelease { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                let count = try SpeakBackup.importData(data)
                importStatus = .success(count)
                store.reload()
            } catch {
                importStatus = .failure(error.localizedDescription)
            }
        case .failure(let err):
            importStatus = .failure(err.localizedDescription)
        }
    }
}

// MARK: - ShareSheet wrapper (UIActivityViewController)

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
