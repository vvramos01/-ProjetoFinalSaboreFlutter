# Saborê - Aplicativo de Receitas

Aplicativo desenvolvido em Flutter para buscar, visualizar e favoritar receitas usando a API pública [DummyJSON Recipes](https://dummyjson.com/docs/recipes).

## O que o app faz

- **Tela inicial (Explorar):** carrega a lista de receitas direto da API logo na abertura, exibindo foto, nome, tempo de preparo, dificuldade e avaliação. Caso alguma imagem falhe, exibe um ícone padrão no lugar.
- **Busca por nome:** consulta o endpoint `/recipes/search`. Ignora espaços extras no início/fim e impede buscas em branco, mostrando um aviso na tela.
- **Detalhes da receita:** abre ingredientes, passo a passo do preparo, tempo total, porções, tipo de refeição e culinária. Ao voltar para a lista, o termo pesquisado continua mantido.
- **Favoritos:** salva e remove receitas na memória durante a sessão (sem duplicar itens) e exibe tudo em uma aba dedicada.
- **Tratamento de estados:** telas específicas para carregamento, erro de rede (com botão para tentar novamente), busca sem resultados e lista de favoritos vazia.

## Decisões técnicas

- **Tela de detalhes:** optei por reaproveitar o objeto completo da receita já retornado na listagem e na busca, pois ele já traz `ingredients` e `instructions`. Assim evitei uma requisição extra em `/recipes/{id}`.
- **Cálculo de tempo e tipos:** `prepTimeMinutes`, `cookTimeMinutes` e `rating` são tratados como `num`. Se faltar um dos tempos, o app indica como parcial; se faltarem os dois, mostra "Não informado".
- **Gerenciamento de estado:** feito com `provider`. O `ReceitasProvider` controla o carregamento da lista (evitando chamadas repetidas a cada rebuild) e o `FavoritosProvider` usa um `Map` indexado pelo `id` da receita para garantir que não haja duplicatas.

## Dependências e SDK

- **Flutter:** 3.50.1 (Dart `>=3.0.0 <4.0.0`)
- **Pacotes (`pubspec.yaml`):**
  - `http: ^1.2.0`
  - `provider: ^6.1.2`

## Como rodar o projeto

Na pasta raiz do projeto (`PesquisaReceitasFlutter`), execute:

```bash
flutter pub get
flutter run