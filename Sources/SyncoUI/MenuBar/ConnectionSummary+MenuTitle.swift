extension ConnectionSummary {
    var menuTitle: String {
        if hasProblem { return "Needs Attention" }
        if hasPendingPairing { return "Pairing Request Waiting" }
        if !isRunning { return "Not Running" }
        if isPaused { return "Syncing Is Paused" }
        if activeTransferCount > 0 {
            return activeTransferCount == 1
                ? "Transferring 1 Item"
                : "Transferring \(activeTransferCount) Items"
        }
        if onlineCount == 0 {
            return pairedCount == 0 ? "No Devices Paired" : "Waiting for Devices"
        }
        return onlineCount == 1 ? "1 Device Connected" : "\(onlineCount) Devices Connected"
    }
}
