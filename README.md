# Sistema Web Flask MVC

Projeto acadêmico de Back-End desenvolvido em **Python** com **Flask**, **Flask-SQLAlchemy** e persistência em banco de dados SQL, estruturado no padrão arquitetural **MVC (Model-View-Controller)**.

## Arquitetura MVC

```text
Back-End_Frameworks-MVC/
├── app/
│   ├── __init__.py                 # Application Factory (create_app) e instância SQLAlchemy
│   ├── config.py                   # Carregamento de variáveis de ambiente (.env) com fallback SQLite
│   ├── models/
│   │   └── user.py                 # Camada Model: tabela `usuarios`
│   ├── controllers/
│   │   ├── auth_controller.py      # Rotas de cadastro, login e logout
│   │   ├── user_controller.py      # Rota inicial e perfil do usuário autenticado
│   │   └── admin_controller.py     # Painel administrativo protegido por RBAC
│   ├── templates/                  # Camada View (Jinja2)
│   │   ├── base.html
│   │   ├── index.html
│   │   ├── login.html
│   │   ├── cadastro.html
│   │   ├── perfil.html
│   │   └── admin_lista.html
│   └── static/
│       └── style.css               # Estilização da interface
├── database/
│   └── schema.sql                  # Script SQL para criação e carga inicial no MySQL Workbench
├── scripts/
│   ├── menu_flask.bat              # Menu interativo (duplo clique no Windows) para iniciar/parar o servidor
│   └── gerenciar_projeto.ps1       # Automação de venv, .env, dependências e servidor Flask
├── .env.example                    # Modelo de configuração de ambiente
├── requirements.txt                # Dependências Python do projeto
└── run.py                          # Entry point com criação de tabelas e seed inicial
```

## Como Executar Localmente

### Modo Rápido no Windows (Recomendado — Menu Automático)

Basta dar **duplo clique** em `scripts\menu_flask.bat` (ou rodar `.\scripts\menu_flask.bat` no terminal) e escolher a opção **`[1]`**.

O menu faz tudo automaticamente com caminhos relativos (funciona em qualquer computador da equipe ou do laboratório):
1. Verifica se o **Python 3** está instalado.
2. Cria o arquivo `.env` a partir do `.env.example` (caso ainda não exista).
3. Cria a `venv` e instala as dependências do `requirements.txt` **apenas se ainda não estiverem instaladas**.
4. Inicia o servidor Flask em `http://127.0.0.1:5000` e abre a aplicação automaticamente no navegador.

> **Pré-requisito único:** ter o **Python 3** instalado (marcando *"Add Python to PATH"* na instalação).

---

### Modo Manual (Windows, Linux ou macOS)

### 1. Clonar o repositório e acessar a pasta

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

Copie o arquivo de exemplo para criar o seu `.env` local:

**Windows (PowerShell):**
```powershell
Copy-Item .env.example .env
```

**Linux / macOS:**
```bash
cp .env.example .env
```

#### Opção A — SQLite (padrão, pronto para rodar sem servidor externo)
O sistema já vem configurado com SQLite como padrão (`sqlite:///meu_banco_flask.db`), inclusive como fallback automático caso o `.env` não seja criado. Basta rodar a aplicação.

#### Opção B — MySQL / MySQL Workbench
1. Execute o script `database/schema.sql` no MySQL Workbench para criar o banco `meu_banco_flask` e a tabela `usuarios`.
2. No arquivo `.env`, atualize a variável `DATABASE_URL` com as suas credenciais:
   ```env
   DATABASE_URL=mysql+pymysql://root:sua_senha@localhost:3306/meu_banco_flask
   ```

### 5. Executar a aplicação

```bash
python run.py
```

Acesse no navegador: `http://127.0.0.1:5000`

Ao iniciar, o `run.py` cria automaticamente as tabelas (`db.create_all()`) e executa o seed idempotente dos usuários iniciais caso ainda não existam no banco.

## Credenciais de Teste (Seed Automático)

| Perfil | E-mail | Senha | Acesso |
| :--- | :--- | :--- | :--- |
| **Administrador** | `admin@email.com` | `admin123` | Início, Meu Perfil e Painel Admin (`/admin/usuarios`) |
| **Usuário Comum** | `marlon@email.com` | `senha123` | Início e Meu Perfil (`/perfil`) |

## Rotas Principais

- `GET /` — Página inicial
- `GET/POST /cadastro` — Cadastro de novo usuário comum
- `GET/POST /login` — Autenticação por e-mail e senha
- `GET /logout` — Encerramento de sessão
- `GET /perfil` — Visualização do perfil do usuário autenticado
- `GET /admin/usuarios` — Listagem geral de usuários (exclusivo para `tipo_usuario == 'admin'`)
