#!/bin/sh
PORT_DIR="$(dirname "$0")"
GAMEDIR="$PORT_DIR/AjusteRelogio"
# Joga todas as mensagens de erro para um arquivo de texto para debug
exec > "$PORT_DIR/log_powkiddy.txt" 2>&1
echo "1. Iniciando script definitivo..."
# Caminhos exatos para o LÖVE compativel com processador ARM
PM_DIR="/opt/system/Tools/PortMaster/runtimes/love_11.5"
LOVE_BIN="$PM_DIR/love.aarch64"
export LD_LIBRARY_PATH="$PM_DIR/libs.aarch64:$LD_LIBRARY_PATH"
if [ -f "/opt/inttools/gptokeyb" ]; then
    KEYB_BIN="/opt/inttools/gptokeyb"
else
    KEYB_BIN="gptokeyb"
fi
echo "2. Iniciando mapeamento de botoes..."
sudo "$KEYB_BIN" "love.aarch64" &
echo "3. Abrindo a interface no LOVE2D..."
# Roda a pasta GAMEDIR direto, sem precisar compactar .love
"$LOVE_BIN" "$GAMEDIR"
echo "4. Interface fechada. Verificando pasta temporaria..."
TIME_FILE="/tmp/new_time.txt"
# Lógica de administrador para aplicar no sistema e no hardware
if [ -f "$TIME_FILE" ]; then
    NEW_TIME=$(cat "$TIME_FILE")
    echo "Nova hora lida: $NEW_TIME. Aplicando via ROOT..."

    # 1. Atualiza a hora virtual do Linux
    sudo date -s "$NEW_TIME"

    # 2. A MÁGICA DO HARDWARE: Grava a hora fisicamente no chip RK817
    sudo hwclock -w 2>/dev/null

    # 3. Salva no arquivo estático do SD por segurança extra
    sudo fake-hwclock save 2>/dev/null

    # 4. Limpa o arquivo para o próximo uso
    rm "$TIME_FILE"
    echo "Sucesso total! Hardware acordado e sincronizado."
else
    echo "Arquivo nao encontrado em /tmp/. O usuario cancelou na interface."
fi
echo "5. Encerrando mapeamento gptokeyb..."
sudo killall -9 gptokeyb
echo "6. Fim do processo!"
