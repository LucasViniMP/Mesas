# Visão Geral do Protótipo

Este documento descreve o plano de desenvolvimento para um protótipo de aplicativo de restaurante em Flutter. O objetivo é criar um MVP (Minimum Viable Product) funcional para validar as funcionalidades essenciais de um sistema de gerenciamento de pedidos.

## Módulos e Funcionalidades

O protótipo será dividido nos seguintes módulos e funcionalidades:

### 1. Autenticação
- **Login**: Uma tela de login aprimorada permite a autenticação por matrícula e senha. O sistema identifica o cargo do usuário (Garçom, Cozinheiro, Balconista) e o redireciona para a tela correspondente.
- **Acesso Rápido para Demonstração**: Botões de atalho na tela de login preenchem automaticamente os campos de matrícula e senha com credenciais pré-definidas para os perfis de Garçom, Cozinheiro e Balconista, facilitando o teste e a demonstração.

### 2. Gerenciamento de Mesas
- **Visualização de Mesas**: O garçom poderá ver uma lista de todas as mesas, com seus respectivos status (livre, ocupada).
- **Abertura e Fechamento de Mesas**: O garçom poderá abrir e fechar mesas, alterando seu status.

### 3. Gerenciamento de Pedidos
- **Criação de Pedidos**: O garçom poderá criar novos pedidos para uma mesa, adicionando itens do cardápio.
- **Visualização e Edição de Pedidos**: O garçom poderá visualizar os itens de um pedido, alterar a quantidade e adicionar observações.
- **Envio de Pedidos**: O garçom poderá enviar o pedido para a cozinha.

### 4. Cozinha
- **Visualização de Pedidos**: A cozinha poderá ver os pedidos recebidos em tempo real.
- **Gerenciamento de Status**: A cozinha poderá alterar o status de um pedido para "em preparo" ou "pronto".
- **Estado Vazio**: Quando não houver pedidos na fila, a tela exibirá uma mensagem informativa com um ícone, evitando a exibição de uma tela em branco e melhorando a experiência do usuário.

### 5. Balconista
- **Visualização de Contas**: O balconista poderá visualizar os pedidos de cada mesa, com o valor total da conta.
- **Fechamento de Contas**: O balconista poderá fechar a conta de uma mesa.
- **Estado Vazio**: Similar à tela da cozinha, uma mensagem amigável e profissional será mostrada quando não houver contas pendentes para fechamento.

## Plano de Desenvolvimento

O desenvolvimento do protótipo seguirá as seguintes etapas:

1. **Configuração do Projeto**: Configuração inicial do projeto Flutter, incluindo a adição de dependências como `go_router` para navegação e `provider` para gerenciamento de estado.
2. **Estrutura de Pastas**: Criação de uma estrutura de pastas organizada para separar os diferentes módulos e funcionalidades do aplicativo.
3. **Criação dos Modelos**: Definição dos modelos de dados para representar as entidades do sistema (usuário, mesa, pedido, item do pedido).
4. **Criação dos Mocks**: Criação de dados simulados para os modelos, para que o aplicativo possa ser testado sem a necessidade de um backend.
5. **Criação das Telas**: Desenvolvimento das telas do aplicativo, com base nos layouts e funcionalidades definidos.
6. **Implementação da Navegação**: Configuração da navegação entre as telas, utilizando o `go_router`.
7. **Implementação do Gerenciamento de Estado**: Utilização do `provider` para gerenciar o estado do aplicativo, como a lista de mesas e os pedidos.
8. **Testes e Refinamentos**: Testes das funcionalidades implementadas e refinamentos na interface do usuário.
