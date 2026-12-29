# StacyDash V4

Dashboard leve e direto para modelos no EdgeTX. O StacyDash reúne, em uma única tela, as informações essenciais de voo e telemetria sem a complexidade de uma interface mais carregada.

O widget foi feito para rádios coloridos com tela **800 × 480** (TX16S MK3) e, em fase de testes, **480 × 320** (TX15). Ele utiliza a interface LVGL do EdgeTX. Ele oferece perfis específicos para helicópteros elétricos, nitro, modelos OMPHOBBY e drones Betaflight com CRSF/ExpressLRS.

**Download da versão mais recente:** [GitHub Releases](https://github.com/vhuzalo/StacyDash/releases/latest)

> **Aviso de segurança:** use por sua conta e risco. O StacyDash apenas lê e exibe a telemetria; ele não envia comandos MSP nem altera a controladora de voo. A única gravação feita pelo widget é o contador de voos em `/flights-count.csv`. Não use o dashboard como substituto para alarmes e verificações de segurança configurados no rádio, ESC ou flight controller.

## Funcionalidades

- headspeed atual e máximo da sessão;
- RPM de cauda, quando disponível;
- estado do governor do Rotorflight, com fallback pelo percentual de throttle;
- estado `ARMED`/`DISARMED` e flags que impedem o arm;
- perfil PID ativo junto ao contador de voos;
- corrente atual e máxima;
- tensão por célula atual e mínima;
- tensão do BEC e mínima;
- temperatura do ESC atual e máxima;
- barra de bateria com percentual e capacidade consumida;
- suporte à estimativa Smart Fuel do Rotorflight (`Bat%`);
- detecção automática de LiPo/LiHV pela tensão por célula;
- perfil de bateria do Rotorflight (`BAT#`);
- qualidade do link e nível da bateria do transmissor;
- tela interna de diagnóstico ExpressLRS com uplink, downlink e extremos da sessão;
- imagem personalizada e nome do modelo;
- contador de voos separado por modelo;
- alertas por voz e vibração para a bateria;
- alertas por vibração para temperatura do ESC e baixa tensão do BEC;
- controle opcional dos LEDs RGB do rádio conforme o estado de arm;
- perfil Nitro com barra e alerta próprios para a bateria do receptor e dois campos de temperatura (`Temp 1` e `Temp 2`);
- 18 opções de tema, incluindo fundo transparente;
- atualização da telemetria e das estatísticas em segundo plano.

## Sensores de telemetria

Os sensores são detectados automaticamente. Não é necessário selecioná-los nas opções do widget, mas os nomes abaixo devem chegar ao EdgeTX **exatamente como escritos** (inclusive maiúsculas e minúsculas).

O dashboard continua funcionando parcialmente quando sensores opcionais não estão disponíveis; nesses campos ele mostra `--` ou `NO DATA`.

### Rotorflight — perfis Electric e Nitro

Para configurar corretamente os sensores de telemetria no Rotorflight, execute o seguinte comando no CLI:

```text
set telemetry_sensors = 3,4,5,6,7,8,43,50,60,88,90,91,99,95,96,15,93,61,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
```

| Sensor | Informação exibida ou uso |
| --- | --- |
| `Hspd` | headspeed, máximo da sessão e validação do estado do motor |
| `Tspd` | RPM da cauda |
| `Vbec` | tensão do BEC; no perfil Nitro, tensão da bateria 2S do receptor |
| `Vcel` | tensão por célula e mínimo da sessão |
| `Cel#` | quantidade de células do pack |
| `Curr` | corrente e máximo da sessão |
| `Capa` | capacidade consumida em mAh |
| `Bat%` | percentual calculado pelo Rotorflight/Smart Fuel |
| `Tesc` | temperatura do ESC e máximo da sessão no perfil Electric; alerta de temperatura do ESC nos dois perfis |
| `EscT` | campo `Temp 1` do perfil Nitro e máximo da sessão |
| `BecT` | campo `Temp 2` do perfil Nitro e máximo da sessão |
| `Gov` | estado do governor e validação do estado do motor |
| `Thr` | percentual de throttle usado como fallback visual quando `Gov` não está disponível |
| `ARM` | estado armado/desarmado (`1` e `3` são tratados como armado) |
| `ARMD` | máscara das flags que impedem o arm |
| `PID#` | número do perfil PID selecionado |
| `BAT#` | número do perfil de bateria |
| `Vbat` | tensão total do pack e validação da presença da bateria |

No perfil Electric, `Bat%` é a fonte preferencial do indicador de carga. Se ele não estiver disponível, o widget estima o percentual a partir de `Vcel`. Por isso, para uma barra funcional, disponibilize `Bat%` **ou** `Vcel`; `Vbat` ajuda a confirmar que há um pack conectado quando `Bat%` é zero.

### Estado do governor sem `Gov`

Quando o sensor `Gov` fornece um estado válido, ele sempre tem prioridade e o dashboard mostra os estados completos do Rotorflight, como `OFF`, `IDLE`, `SPOOLUP`, `ACTIVE`, `AUTOROT` e `BAILOUT`.

Se o modelo não utiliza governor — por exemplo, com o modo Electric Governor desativado no Rotorflight — e `Gov` não está disponível, o componente passa a inferir o estado pelo sensor `Thr`:

| Percentual de `Thr` | Estado exibido |
| --- | --- |
| 0% | `OFF` |
| acima de 0% até 50% | `SPOOLUP` |
| acima de 50% | `ACTIVE` |

Se nem `Gov` nem `Thr` estiverem disponíveis, o componente mostra `--`. Um valor presente, porém desconhecido ou inválido em `Gov`, também mostra `--` em vez de ocultar uma possível mudança futura do protocolo com a inferência de throttle.

### Arm, flags e perfil PID

A topbar mostra `ARMED` ou `DISARMED` a partir de `ARM`. Quando houver flags publicadas por `ARMD`, como `THROTTLE`, `ARM SWITCH`, `NO PREARM`, `FAIL SAFE` e `CALIBRATING`, elas têm prioridade e substituem o estado no mesmo componente. Se `ARMD` não for encontrado, o widget também tenta a fonte `Arming Disable`.

O sensor `PID#` é exibido junto ao contador de voos; por exemplo, `10 Flights · P2`. Alterações de arm, governor e perfil podem ser anunciadas pelos mesmos áudios utilizados no DBK quando suas respectivas opções de voz estiverem ativadas. O primeiro valor recebido apenas inicializa o estado, evitando anúncios indevidos ao abrir ou recarregar o widget.

No perfil Nitro, `Vbec` é tratado como a tensão total de uma bateria de receptor 2S. Os limites mínimo e máximo são configuráveis no widget. A tensão total, a tensão por célula e o mínimo aparecem na barra inferior; os campos `AMPS`, `CELL`, `BEC` e `ESC T` do perfil Electric não são exibidos.

No lugar deles, o perfil Nitro mostra `Temp 1` (sensor `EscT`) e `Temp 2` (sensor `BecT`), na unidade configurada no sensor do EdgeTX (°C ou °F). O comando acima não inclui esses dois sensores: para usá-los, troque dois dos zeros por `23` (`EscT`) e `24` (`BecT`). O Rotorflight envia 0 °C quando o ESC não informa a temperatura; por isso, uma leitura de 0 °C aparece como `--`.

### OMPHOBBY

| Sensor | Informação exibida ou uso |
| --- | --- |
| `NR` | RPM do rotor, máximo da sessão e validação do estado do motor |
| `RxBt` | tensão total do pack |
| `Curr` | corrente e máximo da sessão |
| `Capa` | capacidade consumida em mAh |
| `Bat%` | percentual da bateria |
| `Tmp` | temperatura do ESC e máximo da sessão |

Os receptores OMPHOBBY não fornecem a contagem de células usada pelo widget. O StacyDash deduz esse valor pelo nome do modelo:

- nomes contendo `M1` são tratados como 2S;
- nomes contendo `M2` são tratados como 3S.

Sem `M1` ou `M2` no nome, a tensão por célula e a barra de bateria não podem ser calculadas. O perfil OMPHOBBY não possui fonte para RPM de cauda, tensão de BEC ou estado do governor; esses campos aparecem sem dados.

### Betaflight — CRSF/ExpressLRS

| Sensor | Informação exibida ou uso |
| --- | --- |
| `RxBt` | tensão total do pack e mínimo da sessão |
| `Curr` | corrente e máximo da sessão |
| `Capa` | capacidade consumida em mAh |
| `Bat%` | percentual da bateria, barra e alertas |

O perfil Betaflight assume o contrato CRSF/ExpressLRS e mantém o layout dos demais perfis. O tile `CELL` passa a ser `VBAT`; headspeed, RPM de cauda, governor, BEC, temperatura do ESC, arm e perfil PID permanecem sem dados porque não fazem parte deste perfil básico.

Configure `report_cell_voltage=OFF` no Betaflight para que `RxBt` represente a tensão total do pack. Em **Auto**, a barra e os alertas de percentual dependem de `Bat%`, portanto configure a capacidade da bateria (`bat_capacity`) e a medição de corrente na controladora. Sem `Bat%`, a barra mostra `NO DATA` e o painel continua exibindo tensão, corrente e consumo. A curva LiPo e os alertas por tensão exigem uma fonte separada `Vcel`, em V/célula.

### Link e transmissor

- Qualidade do link: tenta, nesta ordem, `RQly`, `RQLY` e `LQ`; se nenhum existir, usa `RSSI`/`getRSSI()`.
- Bateria do rádio: usa a fonte interna `tx-voltage`. Nas opções do widget, selecione se o pack do transmissor é LiPo ou Li-Ion para ajustar a escala do indicador.

### Diagnóstico ExpressLRS

Configure **ELRS Screen Switch** nas opções do widget e mova a chave escolhida
para alternar entre o dashboard de voo e a tela interna de diagnóstico
ExpressLRS. Em firmwares que entregam interação LVGL ao widget, também é
possível tocar no indicador de sinal para abrir o diagnóstico; o retorno é
feito pela chave configurada.
A tela está disponível nos quatro perfis de aeronave e continua coletando os
extremos da sessão quando não está visível.

A barra superior é a mesma nas duas telas e mantém nome do modelo, timer,
estado de arm ou flags, qualidade do sinal e bateria do transmissor.

| Sensor | Informação exibida |
| --- | --- |
| `RQly` / `RQLY` / `LQ` | qualidade do uplink atual e mínima |
| `1RSS` e `2RSS` | RSSI das antenas do receptor e mínimos |
| `RSNR` | relação sinal/ruído do uplink e mínima |
| `RFMD` | índice do modo RF recebido, sem converter entre tabelas de versões diferentes |
| `TPWR` | potência de transmissão atual e máxima; o valor CRSF `0` é mostrado como `50 mW` |
| `ANT` | antena ativa, apresentada como `A1` ou `A2` |
| `TQly` / `TQLY` | qualidade do downlink atual e mínima |
| `TRSS` | RSSI do downlink e mínimo |
| `TSNR` | relação sinal/ruído do downlink e mínima |

Sensores não descobertos, fora da faixa válida ou sem amostra atual aparecem
como `--`. O histórico é reiniciado ao trocar de modelo, alterar o tipo de
aeronave ou recarregar o widget. Essa tela é apenas informativa: ela não envia
comandos nem altera configurações do módulo ou receptor.

## Instalação

Copie o conteúdo desta pasta para a raiz do cartão SD do rádio, preservando esta estrutura:

```text
/
├── flights-count.csv
├── IMAGES/
└── WIDGETS/
    └── StacyDashV4/
        ├── main.lua
        ├── flights.lua
        ├── status.lua
        ├── themes.lua
        ├── ui.lua
        ├── leds.lua
        ├── elrs.lua
        ├── default.png
        ├── audio/
        │   ├── armed.wav
        │   ├── disarmed.wav
        │   ├── profile.wav
        │   ├── gov/
        │   └── profile/
        └── BatterySounds/
            ├── 50%.wav
            ├── 40%.wav
            ├── 30%.wav
            ├── 20%.wav
            ├── 10%.wav
            ├── 0%.wav
            └── dead.wav
```

Depois:

1. Reinicie o rádio ou recarregue os scripts Lua.
2. Crie uma tela de telemetria de página inteira.
3. Adicione o widget `StacyDashV4`.
4. Selecione o tipo correto em **Aircraft Type**.
5. Configure **Motor Switch** com o controle físico usado para ligar/desligar o motor.

O widget escolhe o layout pela tela do rádio e precisa de uma zona praticamente cheia:

- **800 × 480** (TX16S MK3): mínimo de 760 × 420;
- **480 × 320** (TX15, em fase de testes): mínimo de 460 × 280.

Em outra resolução, o widget exibe uma mensagem de incompatibilidade e não emite alertas.

### Organização do código

O widget é dividido em módulos carregados uma única vez na inicialização:

| Arquivo | Responsabilidade |
| --- | --- |
| `main.lua` | ciclo do widget, telemetria, alertas de bateria e composição da tela |
| `flights.lua` | contador por modelo e persistência segura de `flights-count.csv` |
| `status.lua` | `ARM`, `ARMD`, `PID#` e áudios de transição de arm/governor/perfil |
| `themes.lua` | nomes e paletas dos temas |
| `ui.lua` | criação, cache e atualização eficiente das primitivas LVGL |
| `leds.lua` | animações e cores dos LEDs RGB conforme arm e disable flags |
| `elrs.lua` | sensores, extremos e interface da tela de diagnóstico ExpressLRS |
| `layout_800x480.lua` | posições e fontes do TX16S MK3 |
| `layout_480x320.lua` | posições e fontes do TX15 |

Cada rádio carrega somente o próprio layout. O teste `tests/layout_test.lua` compara a tela do TX16S MK3 com uma referência, objeto por objeto, e confere se o TX15 mostra as mesmas informações.

Essa separação reduz a quantidade de variáveis locais no módulo principal — limitada a 200 pelo Lua do EdgeTX — e permite acrescentar funcionalidades sem concentrar toda a implementação em `main.lua`.

### Deploy pelo computador

Em Linux, o script `deploy.sh` detecta automaticamente um cartão SD ou rádio EdgeTX montado em `/run/media`, `/media` ou `/mnt`:

```bash
./deploy.sh --dry-run
./deploy.sh
```

Se houver mais de um cartão compatível, ou se ele estiver montado em outro local, informe explicitamente a raiz dentro da qual ficam `WIDGETS` e `IMAGES`:

```bash
./deploy.sh /run/media/$USER/EDGETX
```

O modo `--dry-run` apenas lista as operações necessárias. O script compara o conteúdo local com o destino e copia somente arquivos ausentes ou diferentes; arquivos já atualizados são ignorados. Se `/flights-count.csv` já existir no rádio, ele é sempre preservado para não apagar o histórico de voos.

No Windows, abra o PowerShell na pasta do projeto com o cartão SD conectado:

```powershell
.\deploy.ps1 -DryRun
.\deploy.ps1
```

Se a detecção automática não identificar um único cartão, informe a letra da unidade, como `.\deploy.ps1 -DryRun E:\` para simular ou `.\deploy.ps1 E:\` para instalar. O script preserva o contador de voos existente e copia somente arquivos ausentes ou diferentes.

### Releases no GitHub

O workflow `.github/workflows/release.yml` gera automaticamente um pacote pronto para o cartão SD. Para publicar uma versão, crie e envie uma tag iniciada por `v`:

```bash
git tag v1.0.0
git push origin v1.0.0
```

O GitHub Actions criará o release e anexará:

- `StacyDash-v1.0.0.zip`, com `WIDGETS/`, `IMAGES/` e este README na raiz;
- `StacyDash-v1.0.0.zip.sha256`, para conferir a integridade do download.

O pacote não inclui `flights-count.csv`, evitando que uma atualização extraída sobre o cartão apague o histórico. Em uma instalação nova, o widget cria esse arquivo automaticamente ao registrar o primeiro voo. Também é possível copiar o arquivo inicial do repositório ou usar `deploy.sh`, que só o instala quando ainda não existe.

O workflow pode ser executado manualmente na aba **Actions** para testar e baixar o artefato sem criar um GitHub Release. Se existir um arquivo `release-notes/<tag>.md`, ele será usado como descrição; caso contrário, o GitHub gera as notas automaticamente.

## Configuração do widget

| Opção | Função | Padrão |
| --- | --- | --- |
| **Theme** | tema de cores ou fundo transparente | Dark |
| **TX Battery** | química da bateria 2S do transmissor | LiPo |
| **Min. Flight Time (sec)** | duração mínima para registrar um voo | 60 s |
| **Aircraft Type** | Electric, Nitro, OMPHOBBY ou Betaflight | Electric |
| **Batt Reserve %** | reserva removida da escala útil da bateria | 20% |
| **Battery Voice** | ativa anúncios de bateria | desligado |
| **Battery Estimation** | `Auto` prioriza `Bat%`; `LiPo Cell Curve` usa a curva por tensão mesmo com `Bat%` disponível | Auto |
| **Low Battery (V/cell)** | limite de tensão por célula para bateria baixa | 3,60 V |
| **Low Battery Delay (s)** | tempo na faixa de bateria baixa antes do alerta | 6 s |
| **Critical Battery (V/cell)** | limite de tensão por célula para bateria crítica | 3,30 V |
| **Critical Battery Delay (s)** | tempo na faixa crítica antes do alerta | 5 s |
| **Arm/Disarm Voice** | ativa anúncios nas transições armado/desarmado | desligado |
| **Governor Voice** | ativa anúncios das mudanças de estado do governor | desligado |
| **PID Profile Voice** | ativa anúncios das mudanças de perfil PID | desligado |
| **Display LEDs** | ativa o controle dos LEDs RGB do rádio | desligado |
| **Rx Pack Minimum** | tensão considerada vazia no perfil Nitro | 6,60 V |
| **Rx Pack Maximum** | tensão considerada cheia no perfil Nitro | 8,40 V |
| **Motor Switch** | chave física do motor | não definida |
| **ELRS Screen Switch** | chave física que alterna entre dashboard e diagnóstico ExpressLRS | não definida |

### Motor Switch

Escolha a chave física completa, por exemplo `SG`, e não uma condição de posição como “SG para cima”. O widget detecta o movimento da chave e só pausa alertas da bateria de voo quando a telemetria confirma motor parado:

- Rotorflight: pelos estados reconhecidos de `Gov` ou por `Hspd` igual a zero;
- OMPHOBBY: por `NR` igual a zero.

No perfil Betaflight não há RPM/governor no contrato básico para comprovar que os motores pararam. Por segurança, mover a chave não pausa preventivamente os alertas percentuais; ela continua podendo reconhecer e encerrar as repetições de `dead.wav` depois que o aviso crítico começar.

Essa validação evita que um simples movimento de chave silencie um alerta com o motor ainda em funcionamento. Depois que o aviso crítico `dead.wav` começa, mover a chave também reconhece e encerra suas repetições.

### ELRS Screen Switch

Selecione uma chave física completa, como `SH`. O primeiro valor apenas
inicializa o estado; depois disso, cada mudança de posição alterna a tela. Esse
comportamento funciona tanto com chaves de duas posições quanto com chaves de
três posições e não depende do suporte a touch do firmware.

## Alertas

Os alertas de bateria exigem que a controladora reporte `ARM` armado (valor 1 ou 3). Sem esse estado válido, a barra continua exibindo os dados disponíveis e o widget fica sem avisos de bateria. Isso inclui OMPHOBBY e o perfil básico Betaflight, que não fornecem `ARM` ao widget. Com **Display LEDs** ligado, o LED usa a animação circular vermelha durante a vibração e volta à indicação de status ao terminar.

Com **Battery Voice** ativado, o widget anuncia os níveis de 50%, 40%, 30%, 20%, 10% e 0%. Ao chegar a 0%, reproduz `dead.wav` repetidamente até o reconhecimento pela chave do motor. Se um arquivo de percentual estiver ausente, tenta usar a voz numérica do EdgeTX.

O modo **LiPo Cell Curve** usa a tabela de descarga do [lua_avrLiX](https://github.com/vhuzalo/lua_avrLiX) e aplica a reserva configurada ao resultado. Electric usa `Vcel`, OMPHOBBY usa `RxBt` dividido pelo número de células, e Betaflight requer uma fonte adicional `Vcel` em V/célula. Sem uma leitura válida por célula, esse modo mostra `NO DATA`. O perfil Nitro usa as opções do pack do receptor.

Os alertas por tensão de célula funcionam em **Auto** e **LiPo Cell Curve** quando há leitura válida e link. A faixa crítica tem prioridade sobre a faixa baixa. Cada faixa precisa permanecer ativa durante o seu atraso. O alerta vibra e, com **Battery Voice** ativado, anuncia “Low battery” ou “Critical battery”. Repete a cada 6 s enquanto a condição persistir. O widget usa os padrões se o EdgeTX entregar campos novos ausentes, vazios ou zerados ao abrir uma configuração anterior.

No menu do EdgeTX, as tensões são editadas em centivolts (`cV` ou `cV/cell`). Cada incremento equivale a 0,01 V. Por exemplo, use `360` para 3,60 V por célula e `660` para 6,60 V no pack do receptor. Após atualizar uma instalação existente, confira os quatro campos e reinsira os valores personalizados em centivolts se o rádio não os tiver preservado.

As vibrações de segurança funcionam independentemente dos arquivos de áudio:

- bateria de voo: dois pulsos ao cruzar 10% e vibração contínua por alguns segundos ao chegar a 0%;
- temperatura do ESC: um alerta após permanecer acima de 110 °C por 0,5 s; rearma abaixo de 100 °C;
- tensão do BEC: um alerta após permanecer abaixo de 4,8 V por 0,5 s; rearma acima de 5,0 V;
- perfil Nitro: após a bateria do receptor permanecer no mínimo configurado ou abaixo dele por 2 s, vibra repetidamente e, se a voz estiver ativa, repete `dead.wav`.

Alertas dependentes de telemetria não são disparados quando o link foi confirmado como perdido.

Além dos alertas de bateria, a pasta `/WIDGETS/StacyDashV4/audio` contém anúncios de transição para:

- `ARMED` e `DISARMED`;
- governor `OFF`, `IDLE`, `SPOOLUP` e `ACTIVE`;
- troca dos perfis PID 1 a 6.

## LEDs RGB

Com **Display LEDs** ativado, o StacyDash controla a faixa RGB do rádio seguindo o mesmo padrão do DBK:

- disable flags presentes: animação circulante na cor escolhida para `DISARMED`;
- `ARMED`: cor sólida escolhida em **Armed LED Color** (azul por padrão);
- `DISARMED`: cor sólida escolhida em **Disarmed LED Color** (vermelho por padrão);
- opção desativada: LEDs apagados.

As cores disponíveis são vermelho, verde, azul, amarelo, ciano, magenta,
branco, laranja, roxo e rosa. A lista usa valores RGB diretos e não depende do
formato interno do seletor de cores do firmware.

O recurso só atua quando o rádio e a versão do EdgeTX expõem `LED_STRIP_LENGTH`, `setRGBLedColor()` e `applyRGBLedColors()`. Em rádios sem essa API, o módulo não executa nenhuma operação.

## Contador de voos

O widget usa o **Timer 1** do modelo (o primeiro timer do EdgeTX). Um voo é acrescentado quando o tempo decorrido cruza o valor configurado em **Min. Flight Time (sec)**. Portanto, configure esse timer para iniciar durante o voo — normalmente associado à chave ou à condição de motor ativo.

Os totais são armazenados por nome de modelo em `/flights-count.csv`, na raiz do cartão. O mesmo arquivo pode ser compartilhado com outros dashboards compatíveis. Mantenha o cabeçalho e uma linha por modelo:

```csv
model_name,flight_count
# api_ver=1
Goblin,10
```

## Imagem do modelo

Coloque uma imagem PNG ou BMP em `/IMAGES` usando exatamente o nome do modelo configurado no EdgeTX:

```text
/IMAGES/Nimbus 550 V2.png
```

Se não houver uma imagem correspondente ao nome, o widget tenta a imagem selecionada nas configurações do modelo no EdgeTX. Se ela também não estiver disponível, usa `/WIDGETS/StacyDashV4/default.png`. Caracteres inválidos em nomes de arquivo (`\ / : * ? " < > |`) são substituídos por `_` ao procurar a imagem.

## Observações

- O estado e os máximos/mínimos são mantidos apenas durante a sessão atual do widget.
- A telemetria é processada a 10 Hz, inclusive quando outra página do rádio está aberta.
- A reserva de bateria altera a escala mostrada. Com a reserva padrão de 20%, os 20% reais passam a representar 0% utilizável no dashboard.
- Para segurança, mantenha também os alarmes essenciais configurados diretamente no EdgeTX e nos demais componentes do modelo.
