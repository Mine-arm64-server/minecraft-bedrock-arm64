# Minecraft Bedrock Server — Nativo ARM64 (PowerNukkitX 3.0.6 + Playit.gg NXS)

Stack Docker ultra-leve e otimizada para rodar um servidor **Minecraft: Bedrock Edition (`1.26.60` / Protocolo `2225`)** 100% nativo em processadores **ARM64** (Snapdragon / Raspberry Pi / SBCs Linux / CasaOS), sem emulação Box64 e sem necessidade de abrir portas no roteador (CGNAT) graças à integração nativa **NetherNet + Playit.gg NXS**.

## Destaques da Arquitetura

- **Zero Emulação x86_64:** Roda sobre **Eclipse Temurin OpenJDK 21 ARM64** com flags Aikar/G1GC de baixa latência (`MaxGCPauseMillis=30`).
- **NetherNet + Playit.gg NXS Direto:** O próprio PowerNukkitX 3.0.6 gerencia a sinalização HTTP/NXS e o WebRTC na porta `19132`, eliminando proxies intermediários.
- **Servidor Livre (`xboxAuth: false` e `allowList: false`):** Qualquer jogador pode conectar via LAN ou Internet.
- **Afinidade de CPU (`cpuset: 4-7`):** Fixa o processamento pesado de mundo nos núcleos Cortex-A78 de alta performance em SoCs big.LITTLE.
- **Compatível com CasaOS:** Arquivos Compose já incluem metadados `x-casaos` prontos para importação.

## Estrutura de Arquivos

| Arquivo | Descrição |
|---|---|
| `powernukkitx/Dockerfile` | Imagem Java 21 ARM64 com tuning G1GC para o PowerNukkitX |
| `minecraft-bedrock-casaos.yml` | Docker Compose do servidor PowerNukkitX (com suporte CasaOS) |
| `playit-casaos.yml` | Docker Compose do agente de túnel Playit.gg |
| `pnx.example.yml` | Configuração base otimizada (`pnx.yml`) com suporte a NXS/NetherNet |
| `setup-minecraft-bedrock.sh` | Script automatizado de firewall (`nftables`), CPU governor, build e deploy |

## Como Usar

1. Clone o repositório:
   ```bash
   git clone https://github.com/Mine-arm64-server/minecraft-bedrock-arm64.git
   cd minecraft-bedrock-arm64
   chmod +x setup-minecraft-bedrock.sh
   ```

2. Execute o instalador como root:
   ```bash
   sudo ./setup-minecraft-bedrock.sh
   ```

3. Configure o túnel **Minecraft Bedrock (NetherNet)** no painel do [Playit.gg](https://playit.gg):
   - Salve a `SECRET_KEY` do agente Docker em `/DATA/AppData/playit/secret.key`.
   - Salve o token NXS do túnel em `/DATA/AppData/powernukkitx/nxs-token.txt`.
   - Atualize `advertise-addresses` em `/DATA/AppData/powernukkitx/pnx.yml` com o IP:Porta alocado pelo Playit e reinicie o container `minecraft-bedrock`.
