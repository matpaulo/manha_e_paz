import 'package:material_ui/material_ui.dart';

const blivreCredit =
    'Todas as Escrituras em português citadas são da Bíblia Livre (BLIVRE), '
    'Copyright © Diego Santos, Mario Sérgio, e Marco Teles, '
    'http://sites.google.com/site/biblialivre/ - fevereiro de 2018. '
    'Licença Creative Commons Atribuição 3.0 Brasil '
    '(http://creativecommons.org/licenses/by/3.0/br/). '
    'Reprodução permitida desde que devidamente mencionados fonte e autores.';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Créditos')),
        body: const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: SelectableText(
              blivreCredit,
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
        ),
      );
}
