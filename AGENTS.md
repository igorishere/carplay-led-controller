# AGENTS.md

Regras para agentes de código (Claude Code, Codex, Cursor etc.) neste repositório.

**Antes de mexer no código, leia [docs/TECHNICAL.md](docs/TECHNICAL.md)**: estrutura e mapa de arquivos, protocolo, decisões técnicas e dados no App Group. O que o app faz para o usuário está no [README](README.md).

## Contexto

App iOS pessoal (SwiftUI), assinado com Apple ID grátis, que não vai para a App Store. Controla fitas de LED ELK-BLEDOM, com um widget que também aparece no CarPlay.

## Build e validação

```bash
xcodebuild -project LedController.xcodeproj -scheme LedController \
  -destination 'generic/platform=iOS' -allowProvisioningUpdates build
```

- O build exige `Config/Local.xcconfig` com `DEVELOPMENT_TEAM` e `BUNDLE_ID_PREFIX` (modelo: `Local.xcconfig.example`).
- O simulador não tem Bluetooth: dá para compilar e ver a tela, mas o teste real é no iPhone com as fitas.
- Não há testes automatizados. Rode o build e informe o resultado; o usuário valida no iPhone.
- O projeto usa o **formato novo do Xcode 27** (`LedController.xcodeproj/project.xcproj`, em JSON) com pastas sincronizadas: um `.swift` novo em `LedController/`, `LedWidget/` ou `Shared/` entra no target sozinho. Prefira mudanças estruturais (targets, capabilities) pela interface do Xcode; se editar o JSON, valide com `xcodebuild -list`.

## Não faça

- Não adicione o framework CarPlay nem entitlements `com.apple.developer.carplay-*`. O CarPlay é atendido só pelo widget.
- Não escreva Team ID, Bundle ID ou App Group fixos no código ou no projeto. Eles vêm de `Config/Local.xcconfig`.
- Não use nomes pessoais em placeholders ou exemplos (marca/modelo de veículo, nomes das fitas do usuário).
- Não reintroduza a variante que aplica cor no processo do widget (descartada; ver docs/TECHNICAL.md).
- Não reverta as decisões técnicas de docs/TECHNICAL.md sem combinar com o usuário.

## Convenções de código

- **Sem comentários**, nem `// MARK:`. O código se explica pelos nomes; o "porquê" vai em docs/TECHNICAL.md.
- **Um tipo por arquivo**, com o nome do tipo (`Tipo.swift`; extensões em `Tipo+Assunto.swift`). Exceção: as extensões de delegate do `LedManager` ficam no `LedManager.swift`, porque precisam dos membros `private`.
- **Sem logs.** Para troubleshooting, adicione um `Logger` (subsystem `LedController`) temporariamente e remova depois.
- Telas de edição usam o `EditSheet`. Padrões repetidos viram abstração cedo (a partir de 2 usos).
- Swift com `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` no app, SwiftUI e `@Observable`.
- Textos de interface em português.

## Fluxo de trabalho

- Combine com o usuário antes de implementar algo novo ou assumir uma decisão que a documentação não define.
- Trabalhe em etapas: o usuário valida cada uma no iPhone antes da próxima.
- Ao mudar comportamento, estrutura ou decisões, atualize docs/TECHNICAL.md (e o README se mudar algo visível ao usuário).
