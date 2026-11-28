jogos.danipaises.com.br

## Rodar localmente

Na raiz do checkout, execute `python3 -m http.server 8000 --bind 127.0.0.1` e
abra `http://127.0.0.1:8000/`. O portal e os jogos de navegador usam arquivos
estáticos. Alguns jogos carregam dependências externas.

O botão **Como jogar no celular** reúne a instalação dos três servidores de
rede local. O ZIP **Games Países Local** (`games-paises-local.zip`) reúne os dez jogos da sala, Countryballs World Kart e Dani Países Fighter e deve ser atualizado
com `python3 empacotar-portal.py ../dani-paises-jogos`, a partir do projeto
`jogo-desenho`, quando a sala mudar. O ZIP é um download estático e o usuário
inicia a sala no Termux.

O link antigo `rabisca-ai.zip` continua disponível e preserva a pasta `rabisca-ai` para comandos antigos.

O Kart usa Node.js e WebSocket. O Fighter usa Python e WebSocket para os
controles. Nos dois, o navegador da tela principal simula a partida. O Games Países Local usa Node.js e mantém o estado da sala no servidor. Hospedagem estática
entrega o catálogo, as versões de navegador e os downloads. Salas via internet
exigiriam uma implantação própria com HTTPS/WSS, isolamento de salas,
autenticação e testes de latência e reconexão.

O instalador `instalar-games-paises.sh` é gerado junto com o ZIP e oferece instalação por comando único e atalho para Termux:Widget. A publicação dos arquivos atualizados é necessária antes de usar o endereço público.
