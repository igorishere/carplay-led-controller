# LedController

App iOS para controlar fitas de LED Bluetooth genéricas (família **ELK-BLEDOM**, as dos apps *Lotus Lantern* / *Lotus Lamp X*), com um widget que funciona no **CarPlay**. A interface segue a do Lotus Lamp X, só com cor e brilho.

O CarPlay não permite apps desse tipo sem um entitlement da Apple. Este projeto contorna isso usando um **widget** `systemSmall`, que aparece no CarPlay Dashboard (iOS 26+) sem entitlement e funciona com Apple ID grátis.

## Funcionalidades

- **Fitas:** encontra fitas `ELK-BLED…` automaticamente e pergunta se quer conectar cada fita nova. O "+" busca fitas próximas. Cada fita tem toggle de conexão, power, e pode ser renomeada ou removida (deslize).
- **Grupos:** criar, editar e remover. Uma mudança no grupo envia só o que foi alterado; o resto de cada fita é mantido (ex.: trocar a cor preserva o brilho individual).
- **Controle:** roda de cor e sliders RGB (aplicam ao soltar), paleta com as 5 últimas cores daquela fita/grupo, barra de brilho em tempo real e power. No grupo, há uma barra de brilho geral e uma por fita.
- **Widget:** as 3 últimas cores escolhidas no app e `← alvo →` para escolher a fita ou grupo. Funciona com o app fechado, com o iPhone bloqueado e no CarPlay.

## Requisitos

- Xcode 27+
- iPhone com iOS 27.2+ (o simulador não tem Bluetooth)
- Apple ID (a conta grátis basta; nesse caso a instalação expira a cada 7 dias)

## Como rodar

1. Copie `Config/Local.xcconfig.example` para `Config/Local.xcconfig` (ignorado pelo git) e preencha:
   - `DEVELOPMENT_TEAM`: o seu Team ID (Xcode → Settings → Accounts, ou o Membership no site da Apple)
   - `BUNDLE_ID_PREFIX`: um prefixo seu, ex.: `com.seunome`. Bundle IDs e App Group são derivados dele.
2. Abra `LedController.xcodeproj`.
3. Confira em **Signing & Capabilities** que o Team aparece nos dois targets.
4. Conecte o iPhone, selecione o esquema **LedController** e clique em ▶️.
5. Abra o app perto das fitas e toque em **Conectar** em cada fita encontrada (ou use "+" → Adicionar Dispositivo).
6. Adicione o widget **Fitas de LED** na tela inicial e/ou no CarPlay (Ajustes → Geral → CarPlay → [carro] → Widgets).

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `LedController/` | App: tela inicial, tela de controle, busca de fitas, formulário de grupo e tema |
| `LedWidget/` | Extensão do widget |
| `Shared/` | Código usado pelo app e pelo widget: protocolo, modelo, Bluetooth, App Intents e estado do widget |
| `Config/` | `xcconfig` (Team ID e prefixo do Bundle ID), Info.plist extra (modo `bluetooth-central`) e entitlements (App Group) |

## Protocolo ELK-BLEDOM

O service é o `FFF0`, e a escrita é feita na characteristic `FFF3` (write without response).

| Comando | Bytes |
|---|---|
| Cor RGB | `7E 00 05 03 RR GG BB 00 EF` |
| Ligar | `7E 00 04 F0 00 01 FF 00 EF` |
| Desligar | `7E 00 04 00 00 00 FF 00 EF` |
| Brilho | `7E 00 01 BB 00 00 00 00 EF` (BB = 0–100) |

## Decisões técnicas

- **Scan sem filtro + IDs memorizados.** As fitas não anunciam o `FFF0` no scan, e em segundo plano o iOS ignora scans sem filtro. Por isso o app guarda os IDs das fitas no App Group e, em segundo plano, reconecta direto por eles (`retrievePeripherals`).
- **`LiveActivityIntent`.** Com ele, o toque no widget executa a ação no processo do **app**, acordado em segundo plano com `bluetooth-central`. Há um atraso de cerca de 1 a 2 s, que é o tempo do iOS para entregar o intent.
- **Setas do widget sem Bluetooth.** Trocar o alvo só grava no App Group, por isso roda no próprio widget e é instantâneo.
- **Variante no processo do widget.** Foi testada e descartada, porque só funcionava com o app aberto em segundo plano. O código foi removido e fica só no histórico do git.

Mais detalhes (dados salvos, regras de grupo, paleta e histórico) estão em `AGENTS.md`.

## Logs

O app não tem logs. Foram removidos por não serem mais necessários; para um troubleshooting, adicione `Logger(subsystem: "LedController", …)` temporariamente e veja no Console do Mac.
