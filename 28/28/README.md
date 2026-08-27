# Automação — Ed. Plaza Residence

Dois projetos no mesmo painel: o **lazer** e o **Apartamento Tipo 01**. Troque pelo botão no topo.

Endereço: R. Benjamin Braga Filho, 230 — Centro, Apucarana / PR.

## Apartamento Tipo 01

Fonte: `290PLRTPO AI001 Det. Layout Mob. Tipo 01 Final 01 c.pdf` (cozinha integrada e opção II fechada).

| Ambiente | Na planta | Automações |
|----------|-----------|------------|
| Suíte master | King, TV 52", split, cortineiro | Luz, cabeceira, split, TV, cortina |
| Banho master | Suíte master | Luz |
| Suíte 1 | Cama de casal, split | Luz, split, cortina |
| Banho 1 | Suíte 1 | Luz |
| Suíte 2 | Solteiro, TV 32", split | Luz, split, TV, cortina |
| Banho 2 | Suíte 2 | Luz |
| Hall | Entrada | Luz, porta |
| Lavabo | Social | Luz |
| Living | TV 65", sofá, split | Luz, LED, split, TV, cortina |
| Jantar | Mesa 198×122 | Pendentes |
| Cozinha | Integrada / opção II | Luz, bancada, coifa |
| Sacada gourmet | Bancada e cervejeira | Luz, cervejeira |
| Lavanderia | Lava-roupas | Luz, vazamento |
| Área técnica | Aquecedor | Luz, aquecedor |

Cenas: **Bom dia**, **Jantar**, **Filme**, **Boa noite**, **Ausente** e **Cheguei**.

## Lazer

Fonte: `290PLRLAZ AI001 Det. Layout Mob. c.pdf`

Inventário extraído da planta de layout (não é o projeto elétrico). Circuitos de luz, ACs e tomadas ainda precisam do unifilar para bater quadro a quadro.

| Ambiente | Na planta | Automações |
|----------|-----------|------------|
| Piscina | 73,59 m², prainha, pet place | Luz perímetro, subaquática |
| Solário | Solário e prainha | Luz |
| SPA | SPA e reservatório | Luz |
| Banhos da piscina | Masc. / fem. / circulação | Luz |
| Hall da piscina | 20,19 m², elev. social, antecâmara | Luz, presença |
| Lounge | Terraço / lounge 75,96 m² | Luz |
| Sports Bar | 12 pessoas, TV 42", chopp | Luz, AC, TV |
| Varanda Sports Bar | 21 pessoas, geleira | Luz |
| Brinquedoteca | Banho PNE e DML | Luz, AC |
| Game Space | 29,10 m², TV 58", pebolim | Luz, AC, TV |
| Quadra | 45,38 m² | Luz |
| Playground | 57,94 m² | Luz |
| Gourmet | 54 pessoas, TV 42", churras | Luz, AC, TV |
| Cozinha de apoio | Empório, cooktop, gelo | Luz, coifa, máquina de gelo |
| Varanda gourmet | Lounge externo | Luz |
| Fitness | Alongamento, 12 pessoas | Luz, AC |
| Varanda Wellness | Lareira, horta, I.S. | Luz, lareira, irrigação |
| Piscina privativa | 13,83 m², TV 42" | Luz, TV |

Cenas: **Aberto**, **Piscina**, **Piscina à noite**, **Sports Bar**, **Kids**, **Quadra**, **Gourmet**, **Treino**, **Wellness** e **Encerrar**.

## Como abrir o painel

Os arquivos JS usam módulos ES, então é preciso um servidor local (não abra o HTML direto pelo Explorer).

```powershell
node serve.mjs
```

Depois acesse [http://127.0.0.1:5030](http://127.0.0.1:5030). Na rede local, use o IP da máquina na mesma porta.

No painel você:

- troca entre **Áreas comuns** e **Apartamento**
- clica na planta para escolher o ambiente
- liga/desliga luz, ar, TV e equipamentos
- cria e edita cenas de cada projeto

O estado fica salvo no navegador.

## Publicar no Linux

Copie o projeto para o servidor (scp, pendrive ou git) e, na pasta do projeto:

```bash
sudo bash deploy/linux/install.sh
```

O script instala em `/opt/plaza-lazer` e publica:

- **nginx na porta 80**, se o nginx já existir
- **Node.js na porta 5030**, se só houver Node

Forçar um modo:

```bash
sudo bash deploy/linux/install.sh nginx
sudo bash deploy/linux/install.sh node
```

Com Docker:

```bash
sudo docker compose up -d --build
```

Abra `http://IP-DO-SERVIDOR` (porta 80) ou `http://IP-DO-SERVIDOR:5030` (modo Node).

Pacotes do Home Assistant ficam em `/opt/plaza-lazer/homeassistant` — copie `packages/` para `/config/packages/` do HA.

## Home Assistant

1. Copie `homeassistant/configuration.yaml` (ou só o trecho `packages`) para a pasta `config` do HA.
2. Copie `homeassistant/packages/` para `config/packages/`.
3. Ajuste os tópicos MQTT em `mqtt_condominio.yaml` (lazer) e `mqtt_apartamento.yaml` (Tipo 01).
4. Reinicie o Home Assistant e valide as entidades.

### Automações do lazer

- Encerrar áreas comuns às 22h (se estiver Aberto)
- Cena de piscina à noite após o pôr do sol
- Apaga quadra e playground às 23h
- Irrigação da horta às 6h (15 min)

### Automações do Tipo 01

- Hall acende ao abrir a porta (modo em casa)
- Living acende com presença após o pôr do sol
- Living/cozinha apagam após 10 min sem presença
- Alerta de vazamento na lavanderia
- Cena Boa noite às 23h
- Desliga os splits no modo ausente

## O que falta do elétrico

Este levantamento saiu do **layout de mobiliário**, não do projeto elétrico. Para fechar quadro, circuito e carga, envie:

1. Unifilar / quadros do pavimento de lazer
2. Lista de pontos (iluminação, tomadas, força)
3. Memorial ou planilha de cargas

Com isso, cada dispositivo MQTT passa a ter circuito e disjuntor reais.

## Próximos passos com hardware

1. Um Raspberry Pi ou mini PC com Home Assistant OS.
2. Broker MQTT (Mosquitto, já disponível como add-on).
3. Relés/dimmers nas luzes, IR ou integração nativa nos ACs.
4. Painel tablet na portaria apontando para este dashboard.
