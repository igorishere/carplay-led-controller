import CoreBluetooth
import Observation
import WidgetKit

@Observable
final class LedManager: NSObject {
    static let shared = LedManager()

    static let serviceUUID = CBUUID(string: "FFF0")
    static let writeUUID = CBUUID(string: "FFF3")

    private(set) var status = "Iniciando Bluetooth…"
    private(set) var readyIDs: Set<UUID> = []
    private(set) var nearby: [DiscoveredStrip] = []

    private(set) var strips: [KnownStrip] = LedManager.loadKnownStrips() {
        didSet {
            LedStorage.save(strips, key: LedStorage.knownStripsKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    private(set) var groups: [StripGroup] = LedStorage.load(LedStorage.groupsKey) ?? [] {
        didSet {
            LedStorage.save(groups, key: LedStorage.groupsKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    private(set) var stripSettings: [UUID: StripSettings] = LedStorage.load(stripSettingsKey) ?? [:] {
        didSet { LedStorage.save(stripSettings, key: Self.stripSettingsKey) }
    }
    private(set) var palettes: [String: [RGB]] = LedStorage.load(palettesKey) ?? [:] {
        didSet { LedStorage.save(palettes, key: Self.palettesKey) }
    }
    private var dismissedIDs: Set<UUID> = LedStorage.load(dismissedKey) ?? [] {
        didSet { LedStorage.save(dismissedIDs, key: Self.dismissedKey) }
    }

    private static let stripSettingsKey = "stripSettings"
    private static let dismissedKey = "dismissedStripIDs"
    private static let palettesKey = "palettes"
    static let paletteLimit = 5

    private var central: CBCentralManager!
    private var peripherals: [UUID: CBPeripheral] = [:]
    private var writeChars: [UUID: CBCharacteristic] = [:]

    private var lastCommandForLateStrips: (data: [Data], targets: Set<UUID>, expires: Date)?

    var pending: [DiscoveredStrip] {
        nearby.filter { !isKnown($0.id) && !dismissedIDs.contains($0.id) }
    }

    private override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    private static func loadKnownStrips() -> [KnownStrip] {
        if let strips: [KnownStrip] = LedStorage.load(LedStorage.knownStripsKey) { return strips }
        let ids = (LedStorage.defaults.stringArray(forKey: "knownStripIDs") ?? []).compactMap(UUID.init)
        let names: [UUID: String] = LedStorage.load("stripNames") ?? [:]
        return ids.map { KnownStrip(id: $0, name: names[$0] ?? "Fita sem nome") }
    }

    func strip(_ id: UUID) -> KnownStrip? {
        strips.first { $0.id == id }
    }

    func group(_ id: UUID) -> StripGroup? {
        groups.first { $0.id == id }
    }

    func name(for target: LedTarget) -> String {
        switch target {
        case let .strip(id): strip(id)?.name ?? "Fita"
        case let .group(id): group(id)?.name ?? "Grupo"
        }
    }

    func togglePower(_ target: LedTarget) {
        apply(LedChange(isOn: !settings(for: target).isOn), to: target)
    }

    func isKnown(_ id: UUID) -> Bool {
        strips.contains { $0.id == id }
    }

    func isReady(_ id: UUID) -> Bool {
        readyIDs.contains(id)
    }

    func settings(for id: UUID) -> StripSettings {
        stripSettings[id] ?? StripSettings()
    }

    func stripIDs(for target: LedTarget) -> [UUID] {
        let ids: [UUID] = switch target {
        case let .strip(id): [id]
        case let .group(groupID): group(groupID)?.memberIDs ?? []
        }
        let enabled = Set(strips.filter(\.isEnabled).map(\.id))
        return ids.filter(enabled.contains)
    }

    func applyAndWait(_ change: LedChange, to target: LedTarget, timeout: Duration = .seconds(5)) async {
        let ids = Set(stripIDs(for: target))
        apply(change, to: target)
        let deadline = ContinuousClock.now + timeout
        while !ids.isSubset(of: readyIDs), ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(50))
        }
        try? await Task.sleep(for: .milliseconds(200))
    }

    func apply(_ change: LedChange, to target: LedTarget) {
        if case let .group(groupID) = target, let index = groups.firstIndex(where: { $0.id == groupID }) {
            groups[index].settings = change.applied(to: groups[index].settings)
        }
        let ids = stripIDs(for: target)
        for id in ids {
            stripSettings[id] = change.applied(to: settings(for: id))
        }
        send(change.commands.map(\.bytes), to: Set(ids))
    }

    func settings(for target: LedTarget) -> StripSettings {
        switch target {
        case let .strip(id): settings(for: id)
        case let .group(id): group(id)?.settings ?? StripSettings()
        }
    }

    func palette(for target: LedTarget) -> [RGB] {
        palettes[target.rawValue] ?? []
    }

    func choose(_ color: RGB, for target: LedTarget, fromPalette: Bool) {
        apply(LedChange(color: color), to: target)
        WidgetState.recordRecent(color)
        guard !fromPalette else { return }
        palettes[target.rawValue] = palette(for: target).pushingFront(color, limit: Self.paletteLimit)
    }

    func accept(_ strip: DiscoveredStrip) {
        dismissedIDs.remove(strip.id)
        if let index = strips.firstIndex(where: { $0.id == strip.id }) {
            strips[index].isEnabled = true
        } else {
            strips.append(KnownStrip(id: strip.id, name: strip.name))
        }
        connect(strip.id)
    }

    func dismiss(_ strip: DiscoveredStrip) {
        dismissedIDs.insert(strip.id)
    }

    func setEnabled(_ enabled: Bool, for id: UUID) {
        guard let index = strips.firstIndex(where: { $0.id == id }) else { return }
        strips[index].isEnabled = enabled
        if enabled {
            connect(id)
        } else {
            disconnect(id)
        }
        updateStatus()
    }

    func removeStrip(_ id: UUID) {
        disconnect(id)
        strips.removeAll { $0.id == id }
        stripSettings[id] = nil
        palettes[LedTarget.strip(id).rawValue] = nil
        dismissedIDs.insert(id)
        for index in groups.indices {
            groups[index].memberIDs.removeAll { $0 == id }
        }
        updateStatus()
    }

    func renameStrip(_ id: UUID, to name: String) {
        guard let index = strips.firstIndex(where: { $0.id == id }) else { return }
        strips[index].name = name
    }

    @discardableResult
    func addGroup(name: String, memberIDs: [UUID]) -> StripGroup {
        let group = StripGroup(id: UUID(), name: name, memberIDs: memberIDs)
        groups.append(group)
        return group
    }

    func updateGroup(_ group: StripGroup) {
        guard let index = groups.firstIndex(where: { $0.id == group.id }) else { return }
        groups[index] = group
    }

    func deleteGroup(_ id: UUID) {
        groups.removeAll { $0.id == id }
        palettes[LedTarget.group(id).rawValue] = nil
    }

    func searchNearby() {
        guard central.state == .poweredOn else { return }
        nearby.removeAll { !isKnown($0.id) }
        central.stopScan()
        central.scanForPeripherals(withServices: nil)
    }

    private func connect(_ id: UUID) {
        guard central.state == .poweredOn else { return }
        let peripheral = peripherals[id] ?? central.retrievePeripherals(withIdentifiers: [id]).first
        guard let peripheral else { return }
        peripherals[id] = peripheral
        peripheral.delegate = self
        if peripheral.state == .disconnected { central.connect(peripheral) }
    }

    private func disconnect(_ id: UUID) {
        writeChars[id] = nil
        readyIDs.remove(id)
        if let peripheral = peripherals[id] { central.cancelPeripheralConnection(peripheral) }
    }

    private func shouldStayConnected(_ id: UUID) -> Bool {
        strips.contains { $0.id == id && $0.isEnabled }
    }

    private func send(_ commands: [[UInt8]], to targets: Set<UUID>) {
        guard !commands.isEmpty, !targets.isEmpty else { return }
        let packets = commands.map { Data($0) }
        lastCommandForLateStrips = (packets, targets, .now.addingTimeInterval(10))
        for (id, char) in writeChars where targets.contains(id) {
            guard let peripheral = peripherals[id] else { continue }
            for data in packets {
                peripheral.writeValue(data, for: char, type: .withoutResponse)
            }
        }
    }

    private func reconnectKnownStrips() {
        let ids = strips.filter(\.isEnabled).map(\.id)
        ids.forEach(connect)
    }

    private func isLedStrip(name: String?, advertisementData: [String: Any]) -> Bool {
        if let name, name.uppercased().hasPrefix("ELK-BLED") { return true }
        let services = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []
        return services.contains(Self.serviceUUID)
    }

    private func updateStatus() {
        let count = readyIDs.count
        status = count == 0 ? "Procurando fitas…" : "\(count) fita(s) conectada(s)"
    }
}

extension LedManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            reconnectKnownStrips()
            central.scanForPeripherals(withServices: nil)
            updateStatus()
        case .unauthorized: status = "Permissão de Bluetooth negada (Ajustes → LedController)"
        case .poweredOff: status = "Bluetooth desligado"
        default: status = "Bluetooth indisponível"
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? peripheral.name
        guard isLedStrip(name: name, advertisementData: advertisementData) else { return }
        let id = peripheral.identifier
        if peripherals[id] == nil { peripherals[id] = peripheral }
        if !nearby.contains(where: { $0.id == id }) {
            nearby.append(DiscoveredStrip(id: id, name: name ?? "Fita sem nome"))
        }
        if shouldStayConnected(id) { connect(id) }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        writeChars[peripheral.identifier] = nil
        readyIDs.remove(peripheral.identifier)
        updateStatus()
        if shouldStayConnected(peripheral.identifier) { central.connect(peripheral) }
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        if shouldStayConnected(peripheral.identifier) { central.connect(peripheral) }
    }
}

extension LedManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] where service.uuid == Self.serviceUUID {
            peripheral.discoverCharacteristics([Self.writeUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        guard let char = service.characteristics?.first(where: { $0.uuid == Self.writeUUID }) else { return }
        guard shouldStayConnected(peripheral.identifier) else {
            central.cancelPeripheralConnection(peripheral)
            return
        }
        writeChars[peripheral.identifier] = char
        readyIDs.insert(peripheral.identifier)
        updateStatus()
        if let pending = lastCommandForLateStrips, pending.expires > .now,
           pending.targets.contains(peripheral.identifier) {
            for data in pending.data {
                peripheral.writeValue(data, for: char, type: .withoutResponse)
            }
        }
    }
}
