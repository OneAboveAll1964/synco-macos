import Foundation
import Observation
import SyncoCore
import SyncoPower
import SyncoSettings
import SyncoSync
import SyncoTransfer

@MainActor
@Observable
public final class AppViewModel {
    public let state: SyncState
    public let receivedDirectory: URL
    public private(set) var document: SettingsDocument
    public internal(set) var launchAtLoginStatus: LaunchAtLogin.Status
    public private(set) var clips: [ClipHistoryEntry] = []

    let commands: SyncCommands
    private let settings: SettingsStore
    private let clipHistory: ClipHistoryStore?
    private var observation: Task<Void, Never>?
    private var clipsLoop: Task<Void, Never>?

    public init(
        state: SyncState,
        commands: SyncCommands,
        settings: SettingsStore,
        document: SettingsDocument,
        receivedDirectory: URL,
        clipHistory: ClipHistoryStore? = nil
    ) {
        self.state = state
        self.commands = commands
        self.settings = settings
        self.document = document
        self.receivedDirectory = receivedDirectory
        self.clipHistory = clipHistory
        launchAtLoginStatus = LaunchAtLogin.status
    }

    public static func make(
        graph: SyncoGraph,
        paths: TransferPaths = .shared
    ) async -> AppViewModel {
        AppViewModel(
            state: graph.state,
            commands: graph.commands,
            settings: graph.settings,
            document: await graph.settings.snapshot(),
            receivedDirectory: paths.receivedDirectory,
            clipHistory: graph.clipHistory
        )
    }

    public func begin() {
        guard observation == nil else { return }
        refreshLaunchAtLogin()
        SleepGuard.shared.apply(document.keepAwake)
        observation = Task { [weak self] in
            guard let self else { return }
            for await updated in await self.settings.changes() {
                self.apply(updated)
            }
        }
        clipsLoop = Task { [weak self] in
            guard let history = self?.clipHistory else { return }
            for await entries in await history.changes() {
                self?.clips = entries
            }
        }
    }

    public func end() {
        SleepGuard.shared.release()
        clipsLoop?.cancel()
        clipsLoop = nil
        observation?.cancel()
        observation = nil
    }

    var summary: ConnectionSummary {
        ConnectionSummary(state: state)
    }

    public var directionChoice: DirectionChoice {
        DirectionChoice(
            direction: SyncDirection(policy: document.defaultPeerPolicy),
            paused: document.paused
        )
    }

    public var trustedPeers: [TrustedPeerRecord] {
        document.trustedPeers
    }

    var direction: DirectionChoice {
        DirectionChoice(direction: SyncDirection(policy: document.defaultPeerPolicy), paused: false)
    }

    var nearbyPeers: [PeerSnapshot] {
        state.peers.filter { !$0.isTrusted }
    }

    private func apply(_ updated: SettingsDocument) {
        document = updated
        launchAtLoginStatus = LaunchAtLogin.status
        SleepGuard.shared.apply(updated.keepAwake)
    }
}
