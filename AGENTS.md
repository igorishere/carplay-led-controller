# AGENTS.md

Contexto para agentes de código (Claude Code, Codex, Cursor etc.) trabalhando neste repositório.

## Projeto

App iOS (SwiftUI) que controla fitas de LED BLE genéricas da família **ELK-BLEDOM** (apps originais: *Lotus Lantern* / *Lotus Lamp X*), com gestão de fitas e grupos (cor e brilho) e um **widget `systemSmall`** que também aparece no **CarPlay**. O app é para uso pessoal, assinado com Apple ID grátis, e não vai para a App Store.

Um app CarPlay "de verdade" exige entitlement da Apple (categoria Driving task), que este caso não consegue. Por isso o CarPlay é atendido **só pelo widget**. Não tente adicionar o framework CarPlay nem entitlements `com.apple.developer.carplay-*`.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `LedController/` | Target do app (ver tabela de arquivos abaixo) |
| `LedWidget/` | Target `LedWidgetExtension`: `LedWidget.swift` e `LedWidgetBundle.swift` |
| `Shared/` | Compilado nos **dois** targets: protocolo, modelo, Bluetooth, App Intents e estado do widget |
| `Config/` | `Base.xcconfig`, `Local.xcconfig` (fora do git), Info.plist extra do app e entitlements |

### Arquivos principais

Regra: **um tipo por arquivo**, com o nome do tipo (`Tipo.swift`; extensões de tipos externos em `Tipo+Assunto.swift`). Exceção: as extensões de conformidade de delegate do `LedManager` ficam no próprio `LedManager.swift`, porque precisam dos membros `private`.

| Arquivo(s) | Papel |
|---|---|
| `Shared/LedCommand.swift` | Bytes do protocolo (cor, brilho, ligar, desligar) |
| `Shared/RGB.swift`, `StripSettings.swift`, `KnownStrip.swift`, `DiscoveredStrip.swift`, `StripGroup.swift`, `LedTarget.swift`, `LedChange.swift` | Modelo |
| `Shared/LedStorage.swift` | Leitura/escrita JSON no App Group |
| `Shared/LedManager.swift` | Singleton `@Observable` com CoreBluetooth (e delegates), fitas, grupos, estado por fita, paletas e envio de comandos |
| `Shared/WidgetState.swift`, `NamedTarget.swift` | 3 cores recentes globais e alvo selecionado do widget |
| `Shared/LedActionIntent.swift` | Aplicar cor pelo widget (roda no processo do app) |
| `Shared/SelectWidgetTargetIntent.swift` | Setas do widget |
| `Shared/RGB+Color.swift` | Conversões entre `RGB`, `Color` e matiz |
| `Shared/ColorSwatch.swift` | Círculo de cor com borda (paleta e widget) |
| `Shared/Array+Recent.swift` | `pushingFront(_:limit:)`: regra única de "mais recente primeiro, sem repetir, com limite" (paleta e recentes do widget) |
| `LedController/ContentView.swift` + `PendingStripRow`, `StripRow`, `PowerButton` | Tela inicial "Meus Dispositivos" |
| `LedController/TargetDetailView.swift` + `ColorWheel`, `RGBSliders`, `BrightnessBar`, `StripRenameView` | Tela de controle de fita ou grupo |
| `LedController/DeviceSearchView.swift` | Busca de fitas próximas ("Adicionar Dispositivo") |
| `LedController/GroupFormView.swift` | Criar e editar grupo |
| `LedController/EditSheet.swift` | Container padrão das telas de edição (Form + Cancelar/Salvar); toda nova tela de edição deve usá-lo |
| `Shared/String+Trimmed.swift` | `trimmed` para validar nomes |
| `LedController/Theme.swift`, `View+Theme.swift` | Cores e estilo dos cartões |
| `LedWidget/LedWidget.swift` + `LedTimelineProvider`, `LedEntry`, `LedWidgetEntryView` | Widget |

## Build

```bash
xcodebuild -project LedController.xcodeproj -scheme LedController \
  -destination 'generic/platform=iOS' -allowProvisioningUpdates build
```

- O simulador não tem Bluetooth: dá para compilar e ver a tela, mas o teste real precisa de um iPhone físico.
- O build exige `Config/Local.xcconfig` com `DEVELOPMENT_TEAM` e `BUNDLE_ID_PREFIX` (modelo: `Local.xcconfig.example`).
- Não há testes automatizados. A validação é feita no iPhone com as fitas.

## Decisões técnicas (não reverter sem motivo)

### Bluetooth e widget
- **Scan sem filtro + filtro por nome (`ELK-BLED…`).** As fitas não anunciam o service `FFF0` no advertising, ele só aparece depois de conectar.
- **IDs memorizados no App Group.** Em segundo plano o iOS ignora scans sem filtro, então o app reconecta por `retrievePeripherals(withIdentifiers:)`.
- **Widget usa `LiveActivityIntent` (`LedActionIntent`).** O `perform()` roda no processo do **app**, acordado em segundo plano com `UIBackgroundModes = bluetooth-central`. O atraso de ~1–2 s vem do iOS e é um trade-off aceito.
- **Aplicar cor no processo do widget foi testado e descartado** (só funcionava com o app aberto em segundo plano). O código foi removido; está no histórico do git (`LedWidgetActionIntent`). Não reintroduza sem motivo novo.
- **Setas do widget usam `AppIntent` comum (`SelectWidgetTargetIntent`).** Só gravam o alvo no App Group, sem Bluetooth, então rodam no processo do widget e são instantâneas.
- **Identificadores pessoais só em `Config/Local.xcconfig`.** Bundle IDs = `$(BUNDLE_ID_PREFIX).LedController…`, App Group = `$(APP_GROUP_ID)`, lido em runtime pela chave `AppGroupID` do Info.plist. Nunca escreva Team ID, Bundle ID ou App Group fixos no código ou no projeto.
- **Nada de nomes pessoais no código.** Placeholders e exemplos são genéricos (sem marca/modelo de veículo ou nomes de fitas do usuário).

### Fitas e conexão
- **Fita nova pede confirmação.** O scan é automático, mas uma fita desconhecida aparece em "Novas fitas encontradas" com "Conectar" / "Não conectar". Recusar grava o ID em `dismissedStripIDs` e a fita não volta a ser oferecida sozinha; só pelo "+" → "Adicionar Dispositivo".
- **Remover uma fita** (deslize) também a marca como recusada e a tira dos grupos.
- **Toggle de conexão (`KnownStrip.isEnabled`).** Desligado = desconecta e não reconecta. Fitas desligadas são ignoradas por grupos e pelo widget (`stripIDs(for:)` filtra).

### Grupos e estado
- **Grupo aplica só o que mudou.** `LedChange` tem campos opcionais (cor, brilho, power); o grupo envia só os definidos e cada fita mantém o resto. Ex.: trocar a cor do grupo preserva o brilho individual (5% numa, 50% na outra).
- **Estado do grupo** (`StripGroup.settings`) guarda o último valor aplicado pelo grupo (começa em 100% de brilho). As barras individuais mostram o valor real de cada fita.

### Cor, brilho e histórico
- **Brilho aplica em tempo real** enquanto arrasta a barra.
- **Roda de cor e sliders RGB aplicam só ao soltar.** Havia um bug com a roda no app original; se aparecer aqui, a alternativa planejada é um botão de confirmar.
- **Paleta por fita/grupo**: as 5 últimas cores escolhidas pela roda ou sliders daquele alvo, sem botão "+". Tocar numa cor da paleta **não** reordena a paleta. Cor escolhida no grupo entra só na paleta do grupo.
- **Recentes do widget**: as 3 últimas cores escolhidas no app, globalmente (roda, sliders e paleta). Aplicar uma cor pelo widget **não** muda a ordem.

### Visual
- Referência de UI: app **Lotus Lamp X**. Fundo sólido do sistema (preto no escuro, branco no claro), cartões arredondados. O widget usa o fundo padrão do sistema.
- Fora do escopo: música, microfone, cenas, timer, fundo com foto e o seletor de tipo de roda do Lotus.

## Dados no App Group (`LedStorage`)

| Chave | Conteúdo |
|---|---|
| `knownStrips` | `[KnownStrip]` (id, nome, `isEnabled`) |
| `stripSettings` | `[UUID: StripSettings]` (cor, brilho, power por fita) |
| `stripGroups` | `[StripGroup]` |
| `dismissedStripIDs` | Fitas recusadas ou removidas |
| `palettes` | `[LedTarget.rawValue: [RGB]]` (até 5 por alvo) |
| `recentColors` | `[RGB]` (até 3, globais) |
| `widgetTarget` | `LedTarget` selecionado no widget |

`LedTarget.rawValue` é `strip:<UUID>` ou `group:<UUID>`. As chaves antigas `knownStripIDs` e `stripNames` só são lidas uma vez para migrar para `knownStrips`.

## Protocolo ELK-BLEDOM

O service é o `FFF0`, e a escrita é feita na characteristic `FFF3` (write without response).

| Comando | Bytes |
|---|---|
| Cor RGB | `7E 00 05 03 RR GG BB 00 EF` |
| Ligar | `7E 00 04 F0 00 01 FF 00 EF` |
| Desligar | `7E 00 04 00 00 00 FF 00 EF` |
| Brilho | `7E 00 01 BB 00 00 00 00 EF` (BB = 0–100) |

## Convenções

- **Sem comentários no código**, nem `// MARK:`. O código deve se explicar pelos nomes. O "porquê" de decisões não óbvias vai no README e neste arquivo.
- Swift com `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` no app, SwiftUI e `@Observable`.
- Textos de interface em português.
- **Sem logs no código.** Foram removidos por decisão do usuário (código morto). Para troubleshooting, adicione um `Logger` (subsystem `LedController`) temporariamente e remova depois.

## Status

As 6 fases do plano inicial foram implementadas e validadas no iPhone (e o widget no CarPlay). Novas funcionalidades devem ser combinadas com o usuário antes; ele valida cada etapa no aparelho antes da próxima.
