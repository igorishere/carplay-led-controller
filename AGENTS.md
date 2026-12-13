# AGENTS.md

Contexto para agentes de código (Claude Code, Codex, Cursor etc.) trabalhando neste repositório.

## Projeto

App iOS (SwiftUI) que controla fitas de LED BLE genéricas da família **ELK-BLEDOM** (app original: *Lotus Lantern*), com um **widget `systemSmall`** que também aparece no **CarPlay**. O app é para uso pessoal, assinado com Apple ID grátis, e não vai para a App Store.

Um app CarPlay "de verdade" exige entitlement da Apple (categoria Driving task), que este caso não consegue. Por isso o CarPlay é atendido **só pelo widget**. Não tente adicionar o framework CarPlay nem entitlements `com.apple.developer.carplay-*`.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `LedController/` | Target do app: `MyApp.swift` e `ContentView.swift` |
| `LedWidget/` | Target `LedWidgetExtension`: `LedWidget.swift` e `LedWidgetBundle.swift` |
| `Shared/` | Compilado nos **dois** targets: `LedCommand` (protocolo), `LedManager` (CoreBluetooth) e `LedIntents` (App Intents) |
| `Config/` | `Base.xcconfig`, `Local.xcconfig` (fora do git), Info.plist extra do app e entitlements |

O projeto usa o **formato novo do Xcode 27** (`LedController.xcodeproj/project.xcproj`, em JSON), não `project.pbxproj`. As pastas são sincronizadas: um arquivo `.swift` novo dentro de `LedController/`, `LedWidget/` ou `Shared/` entra no target automaticamente, sem editar o projeto. Prefira mudanças estruturais (targets, capabilities) pela interface do Xcode. Se editar o JSON, valide com `xcodebuild -list`.

## Build

```bash
xcodebuild -project LedController.xcodeproj -scheme LedController \
  -destination 'generic/platform=iOS' -allowProvisioningUpdates build
```

- O simulador não tem Bluetooth: dá para compilar e ver a tela, mas o teste real precisa de um iPhone físico.
- O build exige `Config/Local.xcconfig` com `DEVELOPMENT_TEAM` e `BUNDLE_ID_PREFIX` (modelo: `Local.xcconfig.example`).
- Não há testes automatizados. A validação é feita no iPhone com as fitas.

## Decisões técnicas (não reverter sem motivo)

- **Scan sem filtro + filtro por nome (`ELK-BLED…`).** As fitas não anunciam o service `FFF0` no advertising, ele só aparece depois de conectar.
- **IDs memorizados no App Group.** Em segundo plano o iOS ignora scans sem filtro, então o app reconecta por `retrievePeripherals(withIdentifiers:)`.
- **Widget usa `LiveActivityIntent` (`LedActionIntent`).** O `perform()` roda no processo do **app**, acordado em segundo plano com `UIBackgroundModes = bluetooth-central`. O atraso de ~1–2 s vem do iOS e é um trade-off aceito.
- **`LedWidgetActionIntent` / `LedIntentMode.runInWidgetProcess`.** Variante que roda no processo do widget. Foi testada e **descartada** (só funcionava com o app aberto em segundo plano) e fica desligada (`false`).
- **Identificadores pessoais só em `Config/Local.xcconfig`.** Bundle IDs = `$(BUNDLE_ID_PREFIX).LedController…`, App Group = `$(APP_GROUP_ID)`, lido em runtime pela chave `AppGroupID` do Info.plist. Nunca escreva Team ID, Bundle ID ou App Group fixos no código ou no projeto.

## Protocolo ELK-BLEDOM

O service é o `FFF0`, e a escrita é feita na characteristic `FFF3` (write without response).

| Comando | Bytes |
|---|---|
| Cor RGB | `7E 00 05 03 RR GG BB 00 EF` |
| Ligar | `7E 00 04 F0 00 01 FF 00 EF` |
| Desligar | `7E 00 04 00 00 00 FF 00 EF` |

## Convenções

- **Sem comentários no código**, nem `// MARK:`. O código deve se explicar pelos nomes. O "porquê" de decisões não óbvias vai no README e neste arquivo.
- Swift com `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` no app, SwiftUI e `@Observable`.
- Textos de interface em português.
- Logs via `ledLog` (`Logger`, subsystem `LedController`), visíveis no Console do Mac.

## Próximos passos

O app vai fazer a gestão completa (qualquer cor, luminosidade). O widget mostra as **cores usadas recentemente**: o app salva o histórico no App Group e chama `WidgetCenter.shared.reloadAllTimelines()`, e o widget monta os botões a partir desse histórico.
