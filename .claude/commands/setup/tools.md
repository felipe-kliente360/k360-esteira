---
description: Instala Homebrew/winget, Node.js, Claude Code, sf CLI, gh CLI, Antigravity, Java 21
allowed-tools: Bash
---
# Setup — Instalação de Ferramentas (Mac e Windows)

Instala e configura todas as ferramentas necessárias do zero.
Detecta o sistema operacional e usa o gerenciador de pacotes correto.

## Passo 1 — Detectar sistema operacional

```bash
uname -s
# Darwin = Mac | Linux/Windows = verificar contexto
```

---

## Mac (Homebrew)

### 1. Instalar Homebrew se não tiver
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew --version
```

### 2. Instalar ferramentas
```bash
brew install node
brew install @salesforce/sf
brew install gh
brew install git
brew install openjdk@21
brew install --cask claude-code
brew install --cask antigravity
# ou VS Code: brew install --cask visual-studio-code
```

### 3. Configurar Java 21 no PATH

**Apple Silicon (M1/M2/M3/M4):**
```bash
echo 'export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

**Intel Mac:**
```bash
echo 'export PATH="/usr/local/opt/openjdk@21/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 4. Configurar Apex Java Home no Antigravity (ou VS Code)
1. Abre a IDE
2. `Cmd+,` → busca: `apex java home`
3. Localiza: `Salesforcedx-vscode-apex: Java: Home`
4. Clica em "Edit in settings.json"
5. Cola o caminho:
   - Apple Silicon: `/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`
   - Intel: `/usr/local/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`
6. Salva e reinicia a IDE

Para descobrir o caminho exato:
```bash
/usr/libexec/java_home -v 21
```

### 5. Instalar extensão Salesforce na IDE
```bash
# Antigravity
antigravity --install-extension salesforce.salesforcedx-vscode
# VS Code
code --install-extension salesforce.salesforcedx-vscode
```

---

## Windows (winget / PowerShell)

### 1. Verificar winget
```powershell
winget --version
# Se não tiver: instale "App Installer" na Microsoft Store
```

### 2. Instalar ferramentas
```powershell
winget install OpenJS.NodeJS
winget install Salesforce.SalesforceCLI
winget install GitHub.cli
winget install Git.Git
winget install Microsoft.OpenJDK.21
winget install Anthropic.ClaudeCode
winget install Google.Antigravity
# ou VS Code: winget install Microsoft.VisualStudioCode
```

Reiniciar o terminal após instalação para ativar os PATHs.

### 3. Configurar Apex Java Home no Antigravity (ou VS Code)
1. Abre a IDE
2. `Ctrl+,` → busca: `apex java home`
3. Localiza: `Salesforcedx-vscode-apex: Java: Home`
4. Clica em "Edit in settings.json"
5. Cola o caminho (verificar versão exata instalada):
   `C:\Program Files\Microsoft\jdk-21.x.x-hotspot`
6. Salva e reinicia a IDE

Para descobrir o caminho:
```powershell
(Get-Command java).Source
```

### 4. Instalar extensão Salesforce na IDE
```powershell
# Antigravity
antigravity --install-extension salesforce.salesforcedx-vscode
# VS Code
code --install-extension salesforce.salesforcedx-vscode
```

---

## Verificação final (Mac e Windows)

```bash
node --version       # v18+
sf --version         # @salesforce/cli
gh --version         # gh
git --version
java -version        # openjdk 21
claude --version
```

Próximo passo: /project:setup/git
