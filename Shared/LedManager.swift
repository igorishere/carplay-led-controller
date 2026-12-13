import CoreBluetooth
import Observation
import os

let ledLog = Logger(subsystem: "LedController", category: "BLE")

var processTag: String { "\(ProcessInfo.processInfo.processName)#\(ProcessInfo.processInfo.processIdentifier)" }

@Observable
final class LedManager: NSObject {
    static let shared = LedManager()

    static let serviceUUID = CBUUID(string: "FFF0")
    static let writeUUID = CBUUID(string: "FFF3")

    struct Strip: Identifiable {
        let id: UUID
        var name: String
        var isReady: Bool
    }

    private(set) var status = "Iniciando Bluetooth…"
    private(set) var strips: [Strip] = []

    private var central: CBCentralManager!
    private var peripherals: [UUID: CBPeripheral] = [:]
    private var writeChars: [UUID: CBCharacteristic] = [:]

    private var lastCommandForLateStrips: (data: Data, expires: Date)?

    private override init() {
        super.init()
        ledLog.notice("[\(processTag, privacy: .public)] LedManager criado")
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func sendAndWait(_ command: LedCommand, timeout: Duration = .seconds(5)) async -> Bool {
        send(command.bytes)
        let expected = max(knownIDs.count, 1)
        let deadline = ContinuousClock.now + timeout
        while writeChars.count < expected, ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(50))
        }
        try? await Task.sleep(for: .milliseconds(200))
        ledLog.notice("[\(processTag, privacy: .public)] sendAndWait: \(self.writeChars.count)/\(expected) fita(s)")
        return !writeChars.isEmpty
    }

    func setColor(red: UInt8, green: UInt8, blue: UInt8) {
        send(LedCommand.color(red, green, blue).bytes)
    }

    func powerOn() { send(LedCommand.on.bytes) }
    func powerOff() { send(LedCommand.off.bytes) }

    private func send(_ bytes: [UInt8]) {
        let data = Data(bytes)
        lastCommandForLateStrips = (data, .now.addingTimeInterval(10))
        ledLog.notice("[\(processTag, privacy: .public)] send \(data.map { String(format: "%02X", $0) }.joined(), privacy: .public) para \(self.writeChars.count) fita(s)")
        for (id, peripheral) in peripherals {
            ledLog.notice("  fita \(peripheral.name ?? "?", privacy: .public) state=\(peripheral.state.rawValue) ready=\(self.writeChars[id] != nil) canSend=\(peripheral.canSendWriteWithoutResponse)")
        }
        for (id, char) in writeChars {
            guard let peripheral = peripherals[id] else { continue }
            peripheral.writeValue(data, for: char, type: .withoutResponse)
        }
    }

    private static let knownKey = "knownStripIDs"

    private static let defaults = UserDefaults(suiteName: Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String) ?? .standard

    private var knownIDs: [UUID] {
        get { (Self.defaults.stringArray(forKey: Self.knownKey) ?? []).compactMap(UUID.init) }
        set { Self.defaults.set(newValue.map(\.uuidString), forKey: Self.knownKey) }
    }

    private func reconnectKnownStrips() {
        let known = central.retrievePeripherals(withIdentifiers: knownIDs)
        ledLog.notice("[\(processTag, privacy: .public)] reconectando \(known.count) fita(s) conhecida(s)")
        for peripheral in known {
            connectAndRemember(peripheral, name: peripheral.name)
        }
    }

    private func connectAndRemember(_ peripheral: CBPeripheral, name: String?) {
        guard peripherals[peripheral.identifier] == nil else { return }
        peripherals[peripheral.identifier] = peripheral
        strips.append(Strip(id: peripheral.identifier, name: name ?? "Fita sem nome", isReady: false))
        if !knownIDs.contains(peripheral.identifier) { knownIDs.append(peripheral.identifier) }
        peripheral.delegate = self
        central.connect(peripheral)
    }

    private func scanForNewStrips() {
        status = "Procurando fitas…"
        central.scanForPeripherals(withServices: nil)
    }

    private func isLedStrip(name: String?, advertisementData: [String: Any]) -> Bool {
        if let name, name.uppercased().hasPrefix("ELK-BLED") { return true }
        let services = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []
        return services.contains(Self.serviceUUID)
    }

    private func update(_ id: UUID, ready: Bool) {
        if let i = strips.firstIndex(where: { $0.id == id }) {
            strips[i].isReady = ready
        }
        let count = strips.filter(\.isReady).count
        status = count == 0 ? "Procurando fitas…" : "\(count) fita(s) conectada(s)"
    }
}

extension LedManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        ledLog.notice("[\(processTag, privacy: .public)] Bluetooth state=\(central.state.rawValue)")
        switch central.state {
        case .poweredOn:
            reconnectKnownStrips()
            scanForNewStrips()
        case .unauthorized: status = "Permissão de Bluetooth negada (Ajustes → LedController)"
        case .poweredOff: status = "Bluetooth desligado"
        default: status = "Bluetooth indisponível"
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? peripheral.name
        guard isLedStrip(name: name, advertisementData: advertisementData) else { return }
        connectAndRemember(peripheral, name: name)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        ledLog.notice("[\(processTag, privacy: .public)] conectou \(peripheral.name ?? "?", privacy: .public)")
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        ledLog.notice("[\(processTag, privacy: .public)] desconectou \(peripheral.name ?? "?", privacy: .public) erro=\(String(describing: error), privacy: .public)")
        writeChars[peripheral.identifier] = nil
        update(peripheral.identifier, ready: false)
        central.connect(peripheral)
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        central.connect(peripheral)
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
        writeChars[peripheral.identifier] = char
        update(peripheral.identifier, ready: true)
        if let lastCommandForLateStrips, lastCommandForLateStrips.expires > .now {
            peripheral.writeValue(lastCommandForLateStrips.data, for: char, type: .withoutResponse)
        }
    }
}
