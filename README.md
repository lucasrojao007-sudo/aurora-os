# 🌌 Aurora OS

Distribuição Linux **instalável, pronta para máquinas virtuais**, gerada por um
sistema de build reproduzível (`live-build`).

- **Kernel:** Linux (o do Debian 13 "trixie", série 6.12 LTS)
- **Desktop:** XFCE — leve e fluido em VM
- **Instalador:** Calamares (gráfico, em português, ~5 cliques)
- **Boot:** BIOS (legado) **e** UEFI, ISO híbrida (serve em VM e em pendrive)
- **Idioma padrão:** pt-BR, teclado ABNT2, fuso de São Paulo
- **VMs com integração pronta:** QEMU/KVM, virt-manager, GNOME Boxes, Proxmox
  (`qemu-guest-agent` + `spice-vdagent`), VMware (`open-vm-tools`),
  Hyper-V (`hyperv-daemons`) e VirtualBox (driver gráfico do kernel; Guest
  Additions opcionais)

> **Sobre "do zero":** escrever um kernel próprio leva anos. Toda distribuição
> séria (Debian, Fedora, Arch, Mint…) faz o que este projeto faz: reúne o
> kernel Linux + software livre, configura, dá identidade própria e empacota
> numa ISO instalável. Tudo aqui é seu para mudar: nome, pacotes, visual,
> comportamento.

---

## Novidades da versão 2.0

- 4 papéis de parede (Aurora, Nebulosa, Oceano, Pôr do sol) e um seletor no menu
- Tema do GRUB com a identidade do Aurora e detecção automática do Windows (dual boot)
- Loja Aurora: Steam, Heroic, Lutris, Discord, Spotify, OBS, Telegram, Chrome, VS Code e Kdenlive via Flathub
- Mais programas na edição completa: GIMP, Inkscape, Thunderbird, Transmission, Timeshift (backup), Baobab, BleachBit, Geany, ferramentas de desenvolvimento, impressão e Bluetooth
- Notificações escuras, sombras de janela e cursor Breeze (quando disponíveis)

## Edições: completa x leve

Mude uma palavra no `config.env`:

| `EDICAO=` | Tamanho da ISO | O que tem |
|-----------|----------------|-----------|
| `completa` (padrão) | ~2,5 a 3 GB | LibreOffice, VLC, Git, visualizadores, fontes extras |
| `leve` | ~1 GB | Só o essencial. Depois de instalar, use **Instalar programas extras** no menu |

## 1. Compilar a ISO

Você precisa de um Linux (Debian/Ubuntu) com ~15 GB livres e internet.

```bash
unzip aurora-os.zip && cd aurora-os

./build.sh              # compila direto no host (instala as dependências sozinho)
# ou, em qualquer distro com Docker (mais limpo, recomendado):
./build-docker.sh
```

Demora de 15 a 40 minutos na primeira vez. O resultado fica em
`out/aurora-1.0-amd64-AAAAMMDD.iso` (+ arquivo `.sha256`).

Windows/macOS: rode o build dentro de uma VM Debian/Ubuntu, ou no WSL2 com
Docker (`./build-docker.sh`). Não compile em pasta `/mnt/c` (NTFS).

Limpar tudo: `./build.sh --clean`

## 2. Testar em máquina virtual

### Mais rápido: QEMU incluído no projeto
```bash
./test-vm.sh                 # BIOS
./test-vm.sh --uefi          # UEFI (precisa do pacote ovmf)
./test-vm.sh --fresh         # recria o disco virtual
```

### VirtualBox
1. **Nova** → Tipo *Linux*, versão *Debian (64-bit)*.
2. **4 GB de RAM**, **2 CPUs**, disco de **25 GB+**.
3. Em *Tela*: controladora **VMSVGA**, memória de vídeo 128 MB.
4. Em *Armazenamento*: coloque a ISO no leitor óptico. (Opcional: *Sistema →
   Habilitar EFI* para testar UEFI.)
5. Iniciar.

### VMware (Workstation / Player / Fusion)
Nova VM → *Linux → Debian 12/13 64-bit* → usar a ISO → 4 GB RAM, 25 GB disco.
Cópia/cola e redimensionamento de tela funcionam sem instalar nada.

### virt-manager / GNOME Boxes / Proxmox
Crie a VM com a ISO, chipset q35, vídeo **Virtio** (ou QXL), 4 GB RAM, disco
virtio. Para Proxmox ative o *QEMU Guest Agent* nas opções da VM.

### Hyper-V
Geração 2 exige *desmarcar Secure Boot* **ou** escolher o modelo
"Microsoft UEFI Certificate Authority" (o shim assinado do Debian é aceito
neste modelo). Geração 1 funciona direto.

## 3. Instalar

1. Dê boot pela ISO — entra sozinho no desktop live (usuário `aurora`, sem senha).
2. Dê dois cliques em **Instalar Aurora OS** na área de trabalho.
3. Idioma → região/fuso → teclado → **disco** (opção "Apagar disco" é a mais
   simples; na VM isso só afeta o disco virtual) → nome, usuário e senha → *Instalar*.
4. Reinicie e **remova a ISO** do leitor virtual.

## 4. Personalizar

| Quero mudar…                  | Edite…                                              |
|-------------------------------|-----------------------------------------------------|
| Nome, versão, idioma, usuário | `config.env`                                        |
| Programas instalados          | `live/config/package-lists/aurora.list.chroot`      |
| Textos/identidade do sistema  | `live/config/hooks/normal/0100-branding.hook.chroot`|
| Papel de parede               | `live/config/includes.chroot/usr/share/backgrounds/aurora/aurora.svg` |
| Arquivos copiados p/ o sistema| tudo em `live/config/includes.chroot/` (espelha o `/`)|
| Scripts de pós-configuração   | novos `*.hook.chroot` em `live/config/hooks/normal/`|

Exemplos: quer LibreOffice? Adicione `libreoffice` + `libreoffice-l10n-pt-br`
na lista. Quer GNOME no lugar do XFCE? Troque os pacotes de desktop por
`gnome-core` e `gdm3`.

## Novidades da versão 1.1

- Papel de parede próprio (aurora, montanhas e lago) aplicado em qualquer monitor, também na tela de login
- Tema escuro (Greybird-dark ou Adwaita-dark), ícones Papirus-Dark, fontes Inter e JetBrains Mono
- Painel superior translúcido + dock inferior (Navegador, Arquivos, Terminal, Loja, Configurações)
- Menu "Aurora" com logo próprio; instalador com cores e logo do Aurora
- Terminal com paleta própria, prompt colorido e o comando `sobre`
- Boas-vindas ao entrar no modo live, com botão "Instalar agora"
- Firefox sem tela de primeira execução, abrindo a página de boas-vindas do Aurora
- Loja de programas (Synaptic). LibreOffice e VLC ficam de fora para a ISO ser leve (~1 GB): instale depois com `sudo apt install libreoffice vlc`
- Firewall (ufw), zram e earlyoom ligados: melhor desempenho com pouca memória
- Pacotes de visual são opcionais: se um sumir do repositório, o build continua

## 5. Problemas comuns

- **Tela preta/travada no boot na VM:** no menu de boot aperte `e` (GRUB) ou
  `Tab` (syslinux) e acrescente `nomodeset`.
- **Build falha com "pacote não encontrado":** o nome pode ter mudado na sua
  suíte; ajuste a lista de pacotes. Se for o VirtualBox, mantenha
  `INCLUDE_VBOX_GUEST=0`.
- **`debootstrap` não conhece trixie (Ubuntu antigo):** use `./build-docker.sh`.
- **Sem KVM o QEMU fica lento:** ative virtualização na BIOS e use
  `sudo adduser $USER kvm`.
- **Instalador mostra "Debian" em algum lugar:** o hook
  `0200-calamares-branding` faz a troca do nome; o logo você pode trocar em
  `/etc/calamares/branding/*/` via `includes.chroot`.

## 6. Ideias de evolução

- Logo próprio e tema GTK/ícones (Papirus, Arc, Greybird).
- Repositório APT próprio com pacotes seus (`aurora-tools`, etc.).
- Variante "mínima" (só terminal, ~600 MB) e variante servidor.
- Assinar a ISO (GPG) e publicar com `sha256`.
- CI (GitHub Actions) rodando `./build-docker.sh` a cada commit.

## Licença

Os scripts deste projeto são seus: escolha a licença que quiser. O conteúdo da
ISO são pacotes Debian, cada um com a sua licença. Não use a marca/logotipo
"Debian" no nome ou arte da sua distribuição sem seguir a política de marcas
deles — por isso o nome é Aurora OS.
