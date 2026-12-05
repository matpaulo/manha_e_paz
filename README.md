# Versículo do Dia: Semana 1

**Ainda não foi compilado nem testado em Flutter.** Se algo falhar, envie a saída completa do erro.

## Rodar no Windows (PowerShell)

Pré-requisitos: Flutter SDK (Dart 3.3 ou mais novo), Android Studio com um emulador, ou celular
Android com depuração USB. `flutter doctor` deve passar na parte de Android.

    cd versiculo_app
    flutter create --platforms=android,ios --org com.suaempresa .
    flutter pub get
    flutter analyze
    flutter test
    flutter run

Troque `com.suaempresa` pelo seu domínio antes de rodar: ele vira o ID do app nas lojas.
O `flutter create` gera as pastas `android/` e `ios/`. A versão iOS só compila em macOS.

## O que está pronto
- Home com versículo, referência e reflexão
- Gradiente por período, claro e escuro, com transição de 300 ms
- Escolha de versículo por data e período (já aceita temas)
- Botão de tema (automático, claro, escuro), ainda sem salvar
- 30 versículos de teste, embutidos no app

## Como testar os períodos
Mude o relógio do emulador e volte para o app.

## Pendências
- As reflexões são **rascunhos escritos por IA**. Revise e reescreva antes de publicar.
- Faltam 335 versículos; `reflection_extended` está vazio.
- Onboarding, notificações, histórico, favoritos, compartilhar, configurações e créditos: Semana 2.

## Versículos
Texto da BLIVRE, tag `2018.2.0`, arquivos `textos/f4/tr`. Foram removidas só as notas de rodapé
e as marcações do arquivo. Para acrescentar versículos, edite `tools/selecao.json` e rode
`tools/extrair_blivre.py` (instruções no topo do script). Não digite o texto à mão.

Crédito obrigatório: Todas as Escrituras em português citadas são da Bíblia Livre (BLIVRE),
Copyright © Diego Santos, Mario Sérgio, e Marco Teles, http://sites.google.com/site/biblialivre/ -
fevereiro de 2018. Licença Creative Commons Atribuição 3.0 Brasil
(http://creativecommons.org/licenses/by/3.0/br/). Reprodução permitida desde que devidamente
mencionados fonte e autores.
