#!/usr/bin/env zsh

URL="https://md.archlinux.org/s/SxbqukK6IA/download"

# pacman -Qq ya incluye repositorios oficiales y AUR
installed=(${(f)"$(pacman -Qq)"})

# Descarga la lista de sospechosos
raw=$(curl -fsSL "$URL")
suspects=(${(f)"$(echo "$raw" | grep -E '^[a-z0-9][a-z0-9._+-]*$' | sort -u)"})

total=${#suspects[@]}
found_list=()
i=0

spinner=( "⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏" )

draw() {
  local i=$1 total=$2 spin=$3
  local width=35
  local percent=$(( i * 100 / total ))
  local filled=$(( i * width / total ))
  local empty=$(( width - filled ))

  printf "\r%s [" "$spin"
  printf "%${filled}s" | tr ' ' '='
  printf "%${empty}s" | tr ' ' ' '
  printf "] %3d%% (%d/%d)" "$percent" "$i" "$total"
}

spin_i=1

echo "Buscando paquetes sospechosos..."
echo ""

for pkg in $suspects; do
  ((i++))

  # Simplificado: si está en installed, abarca tanto core como AUR
  if (( ${installed[(Ie)$pkg]} )); then
    found_list+=("$pkg")
  fi

  draw "$i" "$total" "${spinner[$spin_i]}"

  ((spin_i++))
  (( spin_i > ${#spinner[@]} )) && spin_i=1

  # Ajustado para una animación más visible (opcional)
  sleep 0.01
done

echo ""
echo ""
echo "Paquetes sospechosos instalados:"
echo "----------------------------"

if (( ${#found_list[@]} == 0 )); then
  echo "¡Felicidades! Ninguno detectado."
else
  for p in $found_list; do
    echo "⚠️  $p"
  done
fi
