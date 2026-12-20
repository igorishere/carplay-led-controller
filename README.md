# LedController

App iOS para controlar fitas de LED Bluetooth genéricas (família **ELK-BLEDOM**, as dos apps *Lotus Lantern* / *Lotus Lamp X*), com um widget que funciona no **CarPlay**. A interface segue a do Lotus Lamp X, só com cor e brilho.

## Funcionalidades

- **Fitas:** encontra fitas `ELK-BLED…` automaticamente e pergunta se quer conectar cada fita nova. O "+" busca fitas próximas. Cada fita tem toggle de conexão e power, e pode ser renomeada ou removida (deslize).
- **Grupos:** criar, editar e remover. Uma mudança no grupo envia só o que foi alterado; o resto de cada fita é mantido (ex.: trocar a cor preserva o brilho individual).
- **Controle:** roda de cor e sliders RGB, paleta com as 5 últimas cores daquela fita ou grupo, barra de brilho e power. No grupo, há uma barra de brilho geral e uma por fita.
- **Widget:** as 3 últimas cores escolhidas no app e `← alvo →` para escolher a fita ou o grupo. Funciona com o app fechado, com o iPhone bloqueado e no CarPlay (com ~1–2 s de atraso).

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

## Documentação técnica

Estrutura do código, protocolo ELK-BLEDOM, decisões técnicas e dados salvos: [docs/TECHNICAL.md](docs/TECHNICAL.md).
