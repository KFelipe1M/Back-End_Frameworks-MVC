# Sistema Web Flask MVC

Projeto acadêmico de Back-End desenvolvido em **Python** com **Flask**, **Flask-SQLAlchemy** e persistência em banco de dados SQL, estruturado no padrão arquitetural **MVC (Model-View-Controller)**.

---
## 👨‍💻 Integrantes do Grupo

| Nome | Matrícula |
|---|---|
| Kauã Filipe Moreno Marques | 01791750 |
| Lucas Teobaldo Cruz | 01802436 |
| Victor Ribeiro Barbosa de Menezes | 01791754 |
| Pablo Henrique Ramos de Oliveira | 01837789 |
| Henry Torres Batista | 01852068 |
| Cezar Augusto Gondim Ferreira  | 01815891 |


---
## Arquitetura e Estrutura do Projeto

```text
Back-End_Frameworks-MVC/
├── app/
│   ├── __init__.py                 # Application Factory (create_app) e instância do SQLAlchemy
│   ├── config.py                   # Variáveis de ambiente (.env) com fallback automático para SQLite
│   ├── models/
│   │   └── user.py                 # Camada Model: tabela `usuarios`
│   ├── controllers/
│   │   ├── auth_controller.py      # Rotas de cadastro, login e logout
│   │   ├── user_controller.py      # Página inicial e perfil do usuário autenticado
│   │   └── admin_controller.py     # Painel administrativo protegido por RBAC
│   ├── templates/                  # Camada View (templates Jinja2)
│   │   ├── base.html
│   │   ├── index.html
│   │   ├── login.html
│   │   ├── cadastro.html
│   │   ├── perfil.html
│   │   └── admin_lista.html
│   └── static/
│       └── style.css               # Estilização global da interface
├── database/
│   └── schema.sql                  # Script SQL oficial para criação e carga inicial no MySQL Workbench
├── scripts/
│   ├── menu_flask.bat              # Menu interativo de automação local (Windows)
│   ├── preparar-ambiente.ps1       # Valida Python, cria venv, instala dependências e gera .env
│   ├── iniciar-servidor.ps1        # Sobe o servidor Flask em segundo plano e aguarda ficar online
│   └── controle-servidor.ps1       # Consulta status, para o servidor e reseta o banco SQLite
├── .env.example                    # Modelo de configuração de variáveis de ambiente
├── requirements.txt                # Dependências Python do projeto
└── run.py                          # Entry point com criação automática das tabelas e seed inicial
```

---

## Pré-requisitos

- **Python 3.10+** instalado (no Windows, marque **"Add Python to PATH"** durante a instalação).
- **Git** instalado para clonar o repositório.

---

## Opção 1 — Execução Rápida com Menu de Automação (Recomendado no Windows)

O projeto possui um menu interativo em `scripts/menu_flask.bat` que automatiza toda a preparação do ambiente e a execução do servidor, sem depender de caminhos fixos (funciona em qualquer computador da equipe ou do laboratório).

### Como abrir o menu

1. Clone o repositório (caso ainda não tenha clonado):
   ```bash
   git clone https://github.com/KFelipe1M/Back-End_Frameworks-MVC.git
   cd Back-End_Frameworks-MVC
   ```
2. Abra o menu de uma das formas abaixo:
   - **Pelo Explorador de Arquivos:** entre na pasta `scripts\` e dê duplo clique em **`menu_flask.bat`**.
   - **Pelo Terminal (PowerShell / CMD):**
     ```powershell
     .\scripts\menu_flask.bat
     ```

### Opções disponíveis no menu

| Tecla | Ação | O que faz |
| :---: | :--- | :--- |
| **`[1]`** | **Iniciar sistema** | Verifica o Python, cria a `venv` se não existir, instala dependências que faltarem, gera o `.env` a partir do `.env.example`, inicia o Flask e abre `http://127.0.0.1:5000/` no navegador. |
| **`[2]`** | **Preparar/reinstalar ambiente** | Cria/valida a `venv`, reinstala todas as bibliotecas de `requirements.txt` e garante o `.env`. |
| **`[3]`** | **Abrir sistema no navegador** | Abre diretamente `http://127.0.0.1:5000/` no navegador padrão. |
| **`[4]`** | **Status do servidor e do banco** | Mostra se a `venv`, `.env`, servidor Flask (porta 5000) e banco SQLite estão ativos, além do total de usuários cadastrados. |
| **`[5]`** | **Parar servidor Flask** | Encerra o servidor Flask em execução mantendo os dados salvos no banco. |
| **`[6]`** | **Resetar banco SQLite local** | Para o servidor, limpa o banco SQLite local e recria as tabelas com os usuários iniciais (útil antes de apresentações). |
| **`[7]`** | **Sair** | Fecha o menu. |

---

## Opção 2 — Execução Manual (Passo a Passo — Windows, Linux ou macOS)

Caso prefira rodar tudo manualmente pelo terminal:

### 1. Clonar o repositório e entrar na pasta
```bash
git clone https://github.com/KFelipe1M/Back-End_Frameworks-MVC.git
cd Back-End_Frameworks-MVC
```

### 2. Criar e ativar o ambiente virtual (`venv`)

**Windows (PowerShell):**
```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
```

**Linux / macOS:**
```bash
python3 -m venv venv
source venv/bin/activate
```

### 3. Instalar as dependências
```bash
pip install -r requirements.txt
```

### 4. Configurar as variáveis de ambiente (`.env`)

Crie o arquivo `.env` a partir do modelo:

**Windows (PowerShell):**
```powershell
Copy-Item .env.example .env
```

**Linux / macOS:**
```bash
cp .env.example .env
```

#### Banco de Dados A — SQLite (Padrão)
Já vem configurado no `.env.example` (`DATABASE_URL=sqlite:///meu_banco_flask.db`) e também funciona como fallback automático caso o `.env` não exista. Não exige servidor externo.

#### Banco de Dados B — MySQL / MySQL Workbench (Opcional)
1. Execute o script `database/schema.sql` no MySQL Workbench para criar o banco `meu_banco_flask`, a tabela `usuarios` e os registros iniciais.
2. No arquivo `.env`, substitua `DATABASE_URL` pelas credenciais do seu servidor MySQL:
   ```env
   DATABASE_URL=mysql+pymysql://root:sua_senha@localhost:3306/meu_banco_flask
   ```

### 5. Iniciar a aplicação
```bash
python run.py
```

Acesse no navegador: **http://127.0.0.1:5000**

Ao iniciar, o `run.py` executa `db.create_all()` e cria automaticamente os usuários iniciais caso ainda não existam no banco.

---

## Caminhos e Rotas da Aplicação

Com o servidor rodando em **`http://127.0.0.1:5000`**, os caminhos disponíveis são:

| Caminho (URL) | Métodos | Acesso | Descrição |
| :--- | :---: | :--- | :--- |
| `http://127.0.0.1:5000/` | `GET` | Público | Página inicial com visão geral do sistema MVC. |
| `http://127.0.0.1:5000/cadastro` | `GET`, `POST` | Público | Formulário de criação de conta (cria usuário `comum` e bloqueia e-mail duplicado). |
| `http://127.0.0.1:5000/login` | `GET`, `POST` | Público | Autenticação por e-mail e senha com criação de sessão. |
| `http://127.0.0.1:5000/perfil` | `GET` | Autenticado | Exibe os dados persistidos do usuário logado (`ID`, `Nome`, `E-mail` e `Tipo`). |
| `http://127.0.0.1:5000/admin/usuarios` | `GET` | Somente `admin` | Painel administrativo protegido por RBAC que lista todos os usuários cadastrados no banco. |
| `http://127.0.0.1:5000/logout` | `GET` | Autenticado | Encerra a sessão ativa e redireciona para `/login`. |

---

## Credenciais de Teste (Seed Automático)

| Perfil | E-mail | Senha | Permissões |
| :--- | :--- | :--- | :--- |
| **Administrador** | `admin@email.com` | `admin123` | Início, Meu Perfil e Painel Admin (`/admin/usuarios`) |
| **Usuário Comum** | `marlon@email.com` | `senha123` | Início e Meu Perfil (`/perfil`) — bloqueado no Painel Admin |
