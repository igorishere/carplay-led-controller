# LedController

App iOS para controlar fitas de LED Bluetooth genéricas (família **ELK-BLEDOM**, as do app *Lotus Lantern*), com um widget que funciona no **CarPlay**.

O CarPlay não permite apps desse tipo sem um entitlement da Apple. Este projeto contorna isso usando um **widget** `systemSmall`, que aparece no CarPlay Dashboard (iOS 26+) sem entitlement e funciona com Apple ID grátis.

## Funcionalidades

- Encontra e conecta automaticamente nas fitas `ELK-BLED…` (várias ao mesmo tempo).
- Troca a cor e liga/desliga as fitas pelo app.
- Widget com 3 cores e liga/desliga, que funciona com o app fechado, com o iPhone bloqueado e no CarPlay.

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
5. Abra o app uma vez perto das fitas, para ele memorizar os IDs delas.
6. Adicione o widget **Fitas de LED** na tela inicial e/ou no CarPlay (Ajustes → Geral → CarPlay → [carro] → Widgets).

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `LedController/` | App (tela SwiftUI) |
| `LedWidget/` | Extensão do widget |
| `Shared/` | Código usado pelo app e pelo widget: protocolo, Bluetooth e App Intents |
| `Config/` | `xcconfig` (Team ID e prefixo do Bundle ID), Info.plist extra (modo `bluetooth-central`) e entitlements (App Group) |

## Protocolo ELK-BLEDOM

O service é o `FFF0`, e a escrita é feita na characteristic `FFF3` (write without response).

| Comando | Bytes |
|---|---|
| Cor RGB | `7E 00 05 03 RR GG BB 00 EF` |
| Ligar | `7E 00 04 F0 00 01 FF 00 EF` |
| Desligar | `7E 00 04 00 00 00 FF 00 EF` |

## Decisões técnicas

- **Scan sem filtro + IDs memorizados.** As fitas não anunciam o `FFF0` no scan, e em segundo plano o iOS ignora scans sem filtro. Por isso o app guarda os IDs das fitas no App Group e, em segundo plano, reconecta direto por eles (`retrievePeripherals`).
- **`LiveActivityIntent`.** Com ele, o toque no widget executa a ação no processo do **app**, acordado em segundo plano com `bluetooth-central`. Há um atraso de cerca de 1 a 2 s, que é o tempo do iOS para entregar o intent.
- **Variante no processo do widget.** Fica atrás do interruptor `LedIntentMode.runInWidgetProcess` e foi descartada, porque só funcionava com o app aberto em segundo plano.

## Logs

Para ver os logs, abra o Console do Mac, selecione o iPhone e filtre por `subsystem:LedController`.
