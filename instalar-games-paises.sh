#!/data/data/com.termux/files/usr/bin/sh
# Instalador do Games Países Local. Não substitui instalações nem atalhos.
set -eu
url=${GAMES_PAISES_URL:-https://jogos.danipaises.com.br/games-paises-local.zip}
for cmd in curl unzip node python3; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    command -v pkg >/dev/null 2>&1 || { echo "Falta $cmd; instale as dependências no Termux." >&2; exit 1; }
    echo 'Instalando dependências: curl, unzip, nodejs e python...'
    pkg install -y curl unzip nodejs python
    break
  fi
done
for cmd in curl unzip node python3; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Dependência ausente: $cmd" >&2; exit 1; }
done
node -e 'if (Number(process.versions.node.split(".")[0]) < 22) process.exit(1)' || { echo 'É necessário Node.js 22 ou superior; atualize-o com pkg upgrade.' >&2; exit 1; }
python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))' || { echo 'É necessário Python 3.10 ou superior; atualize-o com pkg upgrade.' >&2; exit 1; }
work=$(mktemp -d "${TMPDIR:-$HOME}/games-paises.XXXXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
printf 'Baixando a coletânea...\n'
curl -fL -o "$work/pacote.zip" -- "$url"
unzip -q "$work/pacote.zip" -d "$work/extracao"
source_dir="$work/extracao/games-paises-local"
for file in iniciar.sh server.js public/party.html countryballs-world-kart/server.mjs countryballs-world-kart/node_modules/ws/index.js dani-paises-fighter/local/server.py dani-paises-fighter/local/vendor/qrcode/__init__.py; do
  [ -f "$source_dir/$file" ] || { echo "Pacote incompleto: $file" >&2; exit 1; }
done
n=1
while :; do
  suffix=''; [ "$n" -eq 1 ] || suffix="-$n"
  destination="$HOME/games-paises-local$suffix"
  if mkdir "$destination" 2>/dev/null; then break; fi
  if [ ! -e "$destination" ] && [ ! -L "$destination" ]; then echo "Não foi possível criar $destination" >&2; exit 1; fi
  n=$((n + 1))
done
if ! cp -R "$source_dir/." "$destination/"; then
  echo "Cópia incompleta em $destination; verifique o espaço disponível." >&2
  exit 1
fi
mkdir -p "$HOME/.shortcuts"
n=1
while :; do
  suffix=''; [ "$n" -eq 1 ] || suffix="-$n"
  shortcut="$HOME/.shortcuts/Games Paises Local$suffix.sh"
  # noclobber reserva o nome sem substituir atalhos existentes.
  if (set -C; : > "$shortcut") 2>/dev/null; then break; fi
  if [ ! -e "$shortcut" ] && [ ! -L "$shortcut" ]; then echo "Não foi possível criar atalho em $HOME/.shortcuts" >&2; exit 1; fi
  n=$((n + 1))
done
quoted=$(printf '%s' "$destination/iniciar.sh" | sed "s/'/'\\\\''/g")
printf '#!%s/bin/sh\nexec sh '\''%s'\''\n' "${PREFIX:-/data/data/com.termux/files/usr}" "$quoted" > "$shortcut"
chmod 700 "$shortcut"
printf '\nInstalado em: %s\nAtalho criado: %s\n' "$destination" "$shortcut"
printf 'Adicione o widget Termux:Widget à tela inicial e selecione o atalho.\n'
rm -rf "$work"
trap - EXIT HUP INT TERM
# Quando o instalador é recebido por pipe, leia a escolha no terminal real.
if [ -t 0 ]; then exec sh "$destination/iniciar.sh"; fi
if [ -r /dev/tty ] && ( : < /dev/tty ) 2>/dev/null; then exec sh "$destination/iniciar.sh" < /dev/tty; fi
printf 'Sem terminal interativo: iniciando o painel de 12 jogos.\n'
exec sh "$destination/iniciar.sh"
