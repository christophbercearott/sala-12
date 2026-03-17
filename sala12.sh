#!/bin/bash

# ═══════════════════════════════════════════════════════════
#  SALA 12 — Docker Management CLI
#  Usage: ./sala12.sh
# ═══════════════════════════════════════════════════════════

COMPOSE_DIR="/home/ucdc/sala12"
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
PURPLE='\033[0;35m'
GRAY='\033[0;90m'
WHITE='\033[1;37m'
NC='\033[0m'
BOLD='\033[1m'

clear_screen() { clear; }

header() {
    echo -e "${CYAN}"
    echo "  ╔═══════════════════════════════════════════════╗"
    echo "  ║           S A L A   1 2   —   C L I          ║"
    echo "  ║         Docker Management Console             ║"
    echo "  ╚═══════════════════════════════════════════════╝"
    echo -e "${NC}"
}

pause() {
    echo ""
    echo -e "${GRAY}Press any key to return to menu...${NC}"
    read -n 1 -s
}

run_cmd() {
    echo -e "${YELLOW}> $1${NC}"
    echo ""
    eval "$1"
}

# ═══ MAIN MENU ═══
main_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}MAIN MENU${NC}"
        echo ""
        echo -e "  ${CYAN}1${NC}  Start / Stop / Restart"
        echo -e "  ${CYAN}2${NC}  Logs"
        echo -e "  ${CYAN}3${NC}  Container Status"
        echo -e "  ${CYAN}4${NC}  System Resources (GPU/CPU/RAM)"
        echo -e "  ${CYAN}5${NC}  Build"
        echo -e "  ${CYAN}6${NC}  Shell into Container"
        echo -e "  ${CYAN}7${NC}  Cleanup"
        echo -e "  ${CYAN}8${NC}  Edit Files"
        echo -e "  ${CYAN}9${NC}  Quick Actions"
        echo -e "  ${RED}0${NC}  Exit"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 choice
        echo ""

        case $choice in
            1) start_stop_menu ;;
            2) logs_menu ;;
            3) status_menu ;;
            4) resources_menu ;;
            5) build_menu ;;
            6) shell_menu ;;
            7) cleanup_menu ;;
            8) edit_menu ;;
            9) quick_menu ;;
            0) echo -e "${CYAN}Bye!${NC}"; exit 0 ;;
            *) ;;
        esac
    done
}

# ═══ 1. START / STOP / RESTART ═══
start_stop_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}START / STOP / RESTART${NC}"
        echo ""
        echo -e "  ${GREEN}1${NC}  Start ALL containers"
        echo -e "  ${RED}2${NC}  Stop ALL containers"
        echo -e "  ${YELLOW}3${NC}  Restart ALL containers"
        echo -e "  ${YELLOW}4${NC}  Restart mission (after code edit)"
        echo -e "  ${YELLOW}5${NC}  Restart vllm (after model change)"
        echo -e "  ${YELLOW}6${NC}  Restart liveportrait"
        echo -e "  ${YELLOW}7${NC}  Restart whisper"
        echo -e "  ${RED}8${NC}  Force stop EVERYTHING"
        echo -e "  ${RED}9${NC}  Nuclear reset (stop + remove + start)"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) cd "$COMPOSE_DIR" && run_cmd "docker compose up -d"; pause ;;
            2) cd "$COMPOSE_DIR" && run_cmd "docker compose down"; pause ;;
            3) cd "$COMPOSE_DIR" && run_cmd "docker compose restart"; pause ;;
            4) cd "$COMPOSE_DIR" && run_cmd "docker compose restart mission"; pause ;;
            5) cd "$COMPOSE_DIR" && run_cmd "docker compose restart vllm"; pause ;;
            6) cd "$COMPOSE_DIR" && run_cmd "docker compose restart liveportrait"; pause ;;
            7) cd "$COMPOSE_DIR" && run_cmd "docker compose restart whisper"; pause ;;
            8) run_cmd "docker stop \$(docker ps -aq) 2>/dev/null; docker rm \$(docker ps -aq) 2>/dev/null"; pause ;;
            9) cd "$COMPOSE_DIR" && run_cmd "docker compose down --remove-orphans && docker compose up -d"; pause ;;
            0) return ;;
        esac
    done
}

# ═══ 2. LOGS ═══
logs_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}LOGS ${GRAY}(CTRL+C to stop live logs)${NC}"
        echo ""
        echo -e "  ${CYAN}1${NC}  ALL logs (live)"
        echo -e "  ${CYAN}2${NC}  vLLM logs (live)"
        echo -e "  ${CYAN}3${NC}  Mission logs (live)"
        echo -e "  ${CYAN}4${NC}  LivePortrait logs (live)"
        echo -e "  ${CYAN}5${NC}  Whisper logs (live)"
        echo -e "  ${PURPLE}6${NC}  ALL logs (last 50 lines)"
        echo -e "  ${PURPLE}7${NC}  vLLM logs (last 50 lines)"
        echo -e "  ${PURPLE}8${NC}  Mission logs (last 50 lines)"
        echo -e "  ${PURPLE}9${NC}  Search logs for ERROR"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) cd "$COMPOSE_DIR" && run_cmd "docker compose logs -f" ;;
            2) cd "$COMPOSE_DIR" && run_cmd "docker compose logs -f vllm" ;;
            3) cd "$COMPOSE_DIR" && run_cmd "docker compose logs -f mission" ;;
            4) cd "$COMPOSE_DIR" && run_cmd "docker compose logs -f liveportrait" ;;
            5) cd "$COMPOSE_DIR" && run_cmd "docker compose logs -f whisper" ;;
            6) cd "$COMPOSE_DIR" && run_cmd "docker compose logs --tail 50"; pause ;;
            7) cd "$COMPOSE_DIR" && run_cmd "docker compose logs --tail 50 vllm"; pause ;;
            8) cd "$COMPOSE_DIR" && run_cmd "docker compose logs --tail 50 mission"; pause ;;
            9) cd "$COMPOSE_DIR" && run_cmd "docker compose logs 2>&1 | grep -i error | tail -30"; pause ;;
            0) return ;;
        esac
    done
}

# ═══ 3. STATUS ═══
status_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}CONTAINER STATUS${NC}"
        echo ""
        echo -e "  ${CYAN}1${NC}  Sala 12 containers (compose)"
        echo -e "  ${CYAN}2${NC}  ALL running containers"
        echo -e "  ${CYAN}3${NC}  ALL containers (including stopped)"
        echo -e "  ${CYAN}4${NC}  Docker images"
        echo -e "  ${CYAN}5${NC}  Container processes"
        echo -e "  ${CYAN}6${NC}  Docker disk usage"
        echo -e "  ${CYAN}7${NC}  Validate docker-compose.yml"
        echo -e "  ${CYAN}8${NC}  Network info"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) cd "$COMPOSE_DIR" && run_cmd "docker compose ps"; pause ;;
            2) run_cmd "docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'"; pause ;;
            3) run_cmd "docker ps -a --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'"; pause ;;
            4) run_cmd "docker images --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'"; pause ;;
            5) cd "$COMPOSE_DIR" && run_cmd "docker compose top"; pause ;;
            6) run_cmd "docker system df"; pause ;;
            7) cd "$COMPOSE_DIR" && run_cmd "docker compose config --quiet && echo -e '${GREEN}YAML is valid!${NC}' || echo -e '${RED}YAML has errors!${NC}'"; pause ;;
            8) run_cmd "docker network ls && echo '' && docker network inspect sala12_default 2>/dev/null | head -30"; pause ;;
            0) return ;;
        esac
    done
}

# ═══ 4. SYSTEM RESOURCES ═══
resources_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}SYSTEM RESOURCES${NC}"
        echo ""
        echo -e "  ${GREEN}1${NC}  GPU status (nvidia-smi)"
        echo -e "  ${GREEN}2${NC}  GPU live monitor (updates every 2s)"
        echo -e "  ${GREEN}3${NC}  GPU processes only"
        echo -e "  ${CYAN}4${NC}  Docker container stats (live)"
        echo -e "  ${CYAN}5${NC}  Docker container stats (snapshot)"
        echo -e "  ${PURPLE}6${NC}  CPU info"
        echo -e "  ${PURPLE}7${NC}  RAM usage"
        echo -e "  ${PURPLE}8${NC}  Disk usage"
        echo -e "  ${PURPLE}9${NC}  Full system overview"
        echo -e "  ${YELLOW}a${NC}  Network connections (ports)"
        echo -e "  ${YELLOW}b${NC}  System temperature"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1)
                echo -e "${WHITE}═══ NVIDIA GPU STATUS ═══${NC}"
                run_cmd "nvidia-smi"
                pause ;;
            2)
                echo -e "${WHITE}═══ GPU LIVE MONITOR (CTRL+C to stop) ═══${NC}"
                run_cmd "watch -n 2 nvidia-smi" ;;
            3)
                echo -e "${WHITE}═══ GPU PROCESSES ═══${NC}"
                run_cmd "nvidia-smi --query-compute-apps=pid,name,used_memory --format=csv,noheader,nounits 2>/dev/null || echo 'No GPU processes'"
                pause ;;
            4)
                echo -e "${WHITE}═══ DOCKER STATS LIVE (CTRL+C to stop) ═══${NC}"
                run_cmd "docker stats --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.PIDs}}'" ;;
            5)
                echo -e "${WHITE}═══ DOCKER STATS SNAPSHOT ═══${NC}"
                run_cmd "docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}'"
                pause ;;
            6)
                echo -e "${WHITE}═══ CPU INFO ═══${NC}"
                echo -e "${CYAN}Model:${NC} $(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)"
                echo -e "${CYAN}Cores:${NC} $(nproc) cores"
                echo -e "${CYAN}Threads:${NC} $(grep -c processor /proc/cpuinfo) threads"
                echo ""
                echo -e "${WHITE}CPU Usage per core:${NC}"
                run_cmd "mpstat -P ALL 1 1 2>/dev/null || top -bn1 | head -5"
                pause ;;
            7)
                echo -e "${WHITE}═══ RAM USAGE ═══${NC}"
                run_cmd "free -h"
                echo ""
                echo -e "${WHITE}Top RAM consumers:${NC}"
                run_cmd "ps aux --sort=-%mem | head -10"
                pause ;;
            8)
                echo -e "${WHITE}═══ DISK USAGE ═══${NC}"
                run_cmd "df -h / /home"
                echo ""
                echo -e "${WHITE}Docker disk usage:${NC}"
                run_cmd "docker system df"
                echo ""
                echo -e "${WHITE}Sala 12 folder size:${NC}"
                run_cmd "du -sh $COMPOSE_DIR"
                echo ""
                echo -e "${WHITE}HuggingFace cache:${NC}"
                run_cmd "du -sh ~/.cache/huggingface 2>/dev/null || echo 'No cache'"
                pause ;;
            9)
                echo -e "${WHITE}╔═══════════════════════════════════════╗${NC}"
                echo -e "${WHITE}║       FULL SYSTEM OVERVIEW            ║${NC}"
                echo -e "${WHITE}╚═══════════════════════════════════════╝${NC}"
                echo ""
                echo -e "${CYAN}── HOSTNAME ──${NC}"
                hostname
                echo ""
                echo -e "${CYAN}── UPTIME ──${NC}"
                uptime
                echo ""
                echo -e "${CYAN}── CPU ──${NC}"
                echo "$(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs) ($(nproc) cores)"
                echo ""
                echo -e "${CYAN}── RAM ──${NC}"
                free -h | grep Mem
                echo ""
                echo -e "${CYAN}── DISK ──${NC}"
                df -h / | tail -1
                echo ""
                echo -e "${CYAN}── GPU ──${NC}"
                nvidia-smi --query-gpu=name,memory.total,memory.used,memory.free,temperature.gpu,utilization.gpu --format=csv,noheader 2>/dev/null || echo "No GPU"
                echo ""
                echo -e "${CYAN}── DOCKER CONTAINERS ──${NC}"
                docker ps --format '{{.Names}}: {{.Status}}' 2>/dev/null
                echo ""
                echo -e "${CYAN}── NETWORK ──${NC}"
                hostname -I | awk '{print "IP: "$1}'
                echo ""
                echo -e "${CYAN}── SALA 12 URL ──${NC}"
                echo "https://$(hostname -I | awk '{print $1}'):3000"
                pause ;;
            a)
                echo -e "${WHITE}═══ LISTENING PORTS ═══${NC}"
                run_cmd "ss -tlnp | grep -E ':(3000|8000|8001|7860)' || netstat -tlnp 2>/dev/null | grep -E ':(3000|8000|8001|7860)'"
                echo ""
                echo -e "${GRAY}3000=Mission  8000=vLLM  8001=Whisper  7860=LivePortrait${NC}"
                pause ;;
            b)
                echo -e "${WHITE}═══ TEMPERATURES ═══${NC}"
                echo -e "${CYAN}GPU:${NC}"
                nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader 2>/dev/null | while read t; do echo "  ${t}°C"; done
                echo ""
                echo -e "${CYAN}CPU:${NC}"
                sensors 2>/dev/null | grep -i "core\|temp" || cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | while read t; do echo "  $((t/1000))°C"; done || echo "  sensors not installed (apt install lm-sensors)"
                pause ;;
            0) return ;;
        esac
    done
}

# ═══ 5. BUILD ═══
build_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}BUILD${NC}"
        echo ""
        echo -e "  ${CYAN}1${NC}  Build all"
        echo -e "  ${CYAN}2${NC}  Build LivePortrait"
        echo -e "  ${CYAN}3${NC}  Build LivePortrait (no cache — full rebuild)"
        echo -e "  ${CYAN}4${NC}  Build + Start"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) cd "$COMPOSE_DIR" && run_cmd "docker compose build"; pause ;;
            2) cd "$COMPOSE_DIR" && run_cmd "docker compose build liveportrait"; pause ;;
            3) cd "$COMPOSE_DIR" && run_cmd "docker compose build --no-cache liveportrait"; pause ;;
            4) cd "$COMPOSE_DIR" && run_cmd "docker compose up -d --build"; pause ;;
            0) return ;;
        esac
    done
}

# ═══ 6. SHELL ═══
shell_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}SHELL INTO CONTAINER ${GRAY}(type 'exit' to leave)${NC}"
        echo ""
        echo -e "  ${CYAN}1${NC}  Mission"
        echo -e "  ${CYAN}2${NC}  vLLM"
        echo -e "  ${CYAN}3${NC}  LivePortrait"
        echo -e "  ${CYAN}4${NC}  Whisper"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) cd "$COMPOSE_DIR" && run_cmd "docker compose exec mission bash" ;;
            2) cd "$COMPOSE_DIR" && run_cmd "docker compose exec vllm bash" ;;
            3) cd "$COMPOSE_DIR" && run_cmd "docker compose exec liveportrait bash" ;;
            4) cd "$COMPOSE_DIR" && run_cmd "docker compose exec whisper bash" ;;
            0) return ;;
        esac
    done
}

# ═══ 7. CLEANUP ═══
cleanup_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}CLEANUP ${RED}(careful!)${NC}"
        echo ""
        echo -e "  ${YELLOW}1${NC}  Remove unused containers + images"
        echo -e "  ${YELLOW}2${NC}  Remove unused volumes"
        echo -e "  ${YELLOW}3${NC}  Remove unused networks"
        echo -e "  ${RED}4${NC}  Remove ALL unused (containers+images+volumes)"
        echo -e "  ${CYAN}5${NC}  Show disk usage"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) run_cmd "docker system prune -f"; pause ;;
            2) run_cmd "docker volume prune -f"; pause ;;
            3) run_cmd "docker network prune -f"; pause ;;
            4)
                echo -e "${RED}This will remove ALL unused images, containers, volumes!${NC}"
                echo -ne "Are you sure? (y/n): "
                read -n 1 confirm
                echo ""
                if [ "$confirm" = "y" ]; then
                    run_cmd "docker system prune -a -f --volumes"
                fi
                pause ;;
            5) run_cmd "docker system df"; pause ;;
            0) return ;;
        esac
    done
}

# ═══ 8. EDIT FILES ═══
edit_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}EDIT FILES${NC}"
        echo ""
        echo -e "  ${CYAN}1${NC}  Edit main.py (backend)"
        echo -e "  ${CYAN}2${NC}  Edit index.html (frontend)"
        echo -e "  ${CYAN}3${NC}  Edit docker-compose.yml"
        echo -e "  ${CYAN}4${NC}  Edit LivePortrait api.py"
        echo -e "  ${CYAN}5${NC}  Edit LivePortrait Dockerfile"
        echo -e "  ${PURPLE}6${NC}  Show file tree"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) nano "$COMPOSE_DIR/app/main.py" ;;
            2) nano "$COMPOSE_DIR/app/index.html" ;;
            3) nano "$COMPOSE_DIR/docker-compose.yml" ;;
            4) nano "$COMPOSE_DIR/liveportrait/api_sala12.py" ;;
            5) nano "$COMPOSE_DIR/liveportrait/Dockerfile" ;;
            6)
                echo -e "${WHITE}═══ SALA 12 FILE TREE ═══${NC}"
                run_cmd "find $COMPOSE_DIR -maxdepth 3 -not -path '*/\.*' | head -40"
                pause ;;
            0) return ;;
        esac
    done
}

# ═══ 9. QUICK ACTIONS ═══
quick_menu() {
    while true; do
        clear_screen
        header
        echo -e "  ${WHITE}${BOLD}QUICK ACTIONS${NC}"
        echo ""
        echo -e "  ${GREEN}1${NC}  Full restart (down + up)"
        echo -e "  ${GREEN}2${NC}  Restart after code edit (mission only)"
        echo -e "  ${GREEN}3${NC}  Restart after model change (vllm only)"
        echo -e "  ${CYAN}4${NC}  Test vLLM API"
        echo -e "  ${CYAN}5${NC}  Test Whisper API"
        echo -e "  ${CYAN}6${NC}  Test LivePortrait API"
        echo -e "  ${CYAN}7${NC}  Test Mission API"
        echo -e "  ${PURPLE}8${NC}  Show server IP + URL"
        echo -e "  ${PURPLE}9${NC}  Generate new SSL certificate"
        echo -e "  ${GRAY}0${NC}  Back"
        echo ""
        echo -ne "  ${WHITE}Choose: ${NC}"
        read -n 1 c
        echo ""

        case $c in
            1) cd "$COMPOSE_DIR" && run_cmd "docker compose down --remove-orphans && docker compose up -d"; pause ;;
            2) cd "$COMPOSE_DIR" && run_cmd "docker compose restart mission"; pause ;;
            3) cd "$COMPOSE_DIR" && run_cmd "docker compose restart vllm"; pause ;;
            4)
                echo -e "${WHITE}Testing vLLM...${NC}"
                MODEL=$(grep "MODEL = " "$COMPOSE_DIR/app/main.py" | head -1 | cut -d'"' -f2)
                run_cmd "curl -s http://localhost:8000/v1/chat/completions -H 'Content-Type: application/json' -d '{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"Spune salut in romana\"}],\"max_tokens\":50}' | python3 -m json.tool 2>/dev/null || echo 'vLLM not responding'"
                pause ;;
            5)
                echo -e "${WHITE}Testing Whisper...${NC}"
                run_cmd "curl -s http://localhost:8001/v1/models | python3 -m json.tool 2>/dev/null || echo 'Whisper not responding'"
                pause ;;
            6)
                echo -e "${WHITE}Testing LivePortrait...${NC}"
                run_cmd "curl -s http://localhost:7860/health | python3 -m json.tool 2>/dev/null || echo 'LivePortrait not responding'"
                pause ;;
            7)
                echo -e "${WHITE}Testing Mission...${NC}"
                run_cmd "curl -sk https://localhost:3000/ | head -5 || echo 'Mission not responding'"
                pause ;;
            8)
                IP=$(hostname -I | awk '{print $1}')
                echo -e "${WHITE}═══ ACCESS INFO ═══${NC}"
                echo ""
                echo -e "${CYAN}Server IP:${NC}     $IP"
                echo -e "${CYAN}Sala 12 URL:${NC}   ${GREEN}https://$IP:3000${NC}"
                echo -e "${CYAN}vLLM API:${NC}      http://$IP:8000"
                echo -e "${CYAN}Whisper API:${NC}   http://$IP:8001"
                echo -e "${CYAN}LivePortrait API:${NC} http://$IP:7860"
                pause ;;
            9)
                cd "$COMPOSE_DIR"
                run_cmd "openssl req -x509 -newkey rsa:2048 -keyout key.pem -out cert.pem -days 365 -nodes -subj '/CN=sala12'"
                echo -e "${GREEN}Certificate generated! Restart mission to apply.${NC}"
                pause ;;
            0) return ;;
        esac
    done
}

# ═══ RUN ═══
main_menu
