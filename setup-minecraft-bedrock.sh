#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "Execute com sudo: sudo ./setup-minecraft-bedrock.sh"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== [1/4] Liberando portas 19132, 19133, 7551 (TCP+UDP) no nftables ==="
mkdir -p /etc/nftables.d
cat <<'EOF' > /etc/nftables.d/55_minecraft_bedrock.nft
#!/usr/sbin/nft -f

table inet filter {
	chain input {
		tcp dport { 19132, 19133, 7551 } accept comment "Minecraft Bedrock NetherNet TCP"
		udp dport { 19132, 19133, 7551 } accept comment "Minecraft Bedrock Official UDP"
	}
	chain forward {
		tcp dport { 19132, 19133, 7551 } accept comment "Allow forwarding Minecraft Bedrock TCP"
		udp dport { 19132, 19133, 7551 } accept comment "Allow forwarding Minecraft Bedrock UDP"
	}
}
EOF
chmod 644 /etc/nftables.d/55_minecraft_bedrock.nft
if ! nft list chain inet filter input 2>/dev/null | grep -q "Minecraft Bedrock NetherNet TCP"; then
    nft -f /etc/nftables.d/55_minecraft_bedrock.nft
fi

echo "=== [2/4] Ativando CPU Modo Jogo + Tuning ZRAM/Kernel UDP ==="
for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    [ -w "$g" ] && echo schedutil > "$g"
done
for m in /sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq \
         /sys/devices/system/cpu/cpu5/cpufreq/scaling_max_freq \
         /sys/devices/system/cpu/cpu6/cpufreq/scaling_max_freq \
         /sys/devices/system/cpu/cpu7/cpufreq/scaling_max_freq; do
    [ -w "$m" ] && echo 2400000 > "$m"
done

mkdir -p /etc/sysctl.d
cat <<'EOF' > /etc/sysctl.d/99-minecraft-server.conf
vm.swappiness = 40
vm.page-cluster = 0
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 50
vm.vfs_cache_pressure = 50
vm.dirty_background_ratio = 5
vm.dirty_ratio = 15
net.core.rmem_default = 1048576
net.core.wmem_default = 1048576
net.core.rmem_max = 8388608
net.core.wmem_max = 8388608
net.core.netdev_max_backlog = 4096
EOF
sysctl -p /etc/sysctl.d/99-minecraft-server.conf >/dev/null 2>&1 || true

echo "=== [3/4] Construindo imagem Java 21 ARM64 do PowerNukkitX ==="
docker build --network=host -t powernukkitx-arm64:latest ./powernukkitx

echo "=== [4/4] Baixando PowerNukkitX 3.0.6 e subindo containers ==="
mkdir -p /DATA/AppData/powernukkitx /DATA/AppData/playit
if [ ! -f /DATA/AppData/powernukkitx/powernukkitx.jar ]; then
    curl -fL --retry 3 -o /DATA/AppData/powernukkitx/powernukkitx.jar \
        https://github.com/PowerNukkitX/PowerNukkitX/releases/download/3.0.6/powernukkitx.jar
fi
if [ ! -f /DATA/AppData/powernukkitx/pnx.yml ]; then
    cp ./pnx.example.yml /DATA/AppData/powernukkitx/pnx.yml
fi

docker compose -f ./minecraft-bedrock-casaos.yml up -d
docker compose -f ./playit-casaos.yml up -d

echo "✅ PowerNukkitX 3.0.6 (ARM64 Nativo) + Playit.gg iniciados!"
