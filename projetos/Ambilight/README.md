# Ambilight com Arduino / ESP32 + LEDs endereçáveis

O PC captura a tela e envia as cores pela USB, e o microcontrolador acende a fita
de LED atrás da TV ou do monitor. O sketch usa o protocolo **Adalight**, aceito
pelo Hyperion.ng, HyperHDR e Prismatik.

## Material

| Item | Observação |
|---|---|
| Arduino Uno/Nano **ou** ESP32/ESP8266 | Uno/Nano: até ~300 LEDs |
| Fita WS2812B (5 V) | 30 ou 60 LEDs/m |
| Fonte 5 V | ~20–30 mA por LED no uso real (60 LEDs → fonte de 2–3 A) |
| Resistor 330–470 Ω | Em série na linha de dados |
| Capacitor eletrolítico 1000 µF / 10 V | Nos terminais da fonte |
| *(ESP32/ESP8266)* 74AHCT125 | Converte o sinal de 3,3 V para 5 V; muitas fitas funcionam sem ele |

## Ligação

```
Fonte 5V (+) ──────┬──────────────► 5V da fita
                   = 1000 µF
Fonte 5V (−) ──────┴──────┬───────► GND da fita
                          └───────► GND do Arduino   (GND comum é obrigatório!)

Arduino pino 6 ──[ 330 Ω ]────────► DIN da fita (lado da seta ►)
```

- **Não alimente a fita pelo 5 V do Arduino.** Use a fonte externa.
- **Não ligue o +5 V da fonte ao Arduino**, que já é alimentado pela USB. Ligar os dois pode
  fazer a fonte mandar corrente de volta para a porta USB do PC.
- Em fitas longas, ligue 5 V e GND também na outra ponta, para não ficar amarelado no fim.
- O Arduino continua alimentado pela USB do PC, que também leva os dados.

### GND comum: por que é obrigatório

O sinal de dados que sai do Arduino é uma tensão medida em relação ao GND **dele**. A
fita lê esse sinal em relação ao GND **da fonte dela**. Se os dois GNDs não estiverem
ligados, eles não têm uma referência em comum, e a fita recebe lixo. O resultado é a fita
não acender, piscar ou mostrar cores aleatórias.

**Regra:** o GND (negativo) de **todas** as fontes e o do Arduino ficam ligados entre si.
Só o negativo: os positivos (+5 V) **não** se ligam entre si.

Use um fio de GND tão grosso quanto o de +5 V, porque toda a corrente da fita volta por
ele. Um GND fino esquenta e causa queda de tensão.

### Usando mais de uma fonte

Em fitas grandes, é comum dividir a fita em trechos, com uma fonte para cada:

- Ligue os **GNDs de todas as fontes juntos**, e também ao GND do Arduino.
- **Não ligue os +5 V de fontes diferentes entre si.** Duas fontes nunca têm exatamente a
  mesma tensão, e uma empurra corrente na outra. Corte, ou deixe desconectada, a trilha de
  +5 V entre os trechos. As trilhas de **dados** e de **GND** continuam ligadas.

```
Fonte A (+) ──► 5V trecho 1 ║ (5V cortado aqui) ║ 5V trecho 2 ◄── Fonte B (+)
Fonte A (−) ──► GND ────────╫───────────────────╫── GND ◄─────── Fonte B (−)
                DIN ────────╫──── dados ────────╫── DIN
Fonte A (−) ──► GND do Arduino
```

## Montagem dos LEDs

Comece num canto, por exemplo no canto inferior esquerdo, olhando a TV de frente, e
siga em um sentido só. Anote:

- quantos LEDs há em **cada lado** (em cima, embaixo, esquerda, direita);
- o **canto onde começa** e o **sentido** (horário ou anti-horário).

Essas informações vão na configuração do software do PC.

## Gravando o sketch

1. Na IDE do Arduino, instale a biblioteca **FastLED** em *Ferramentas → Gerenciar Bibliotecas*.
2. Abra `Ambilight.ino` e ajuste o bloco **CONFIGURAÇÃO**:
   - `NUM_LEDS`: total de LEDs;
   - `DATA_PIN`: pino de dados (padrão: 6 no Arduino, 16 no ESP32, 2 no ESP8266);
   - `MAX_MILLIAMPS`: capacidade da sua fonte, em mA;
   - `SERIAL_BAUD`: deixe 115200 no Uno/Nano.
3. Grave na placa. Ao ligar, a fita pisca **vermelho → verde → azul**.
   Se as cores saírem trocadas, mude `COLOR_ORDER` (de `GRB` para `RGB`, por exemplo).

## Software no PC

Use **um** dos programas abaixo e feche a IDE do Arduino, porque só um programa pode
usar a porta serial de cada vez.

### Prismatik (Windows, mais simples)
1. Instale o *Prismatik (unofficial)*.
2. No assistente, escolha **Adalight**, selecione a porta COM e o baud rate **115200**.
3. Informe a quantidade de LEDs em cada lado e ajuste as zonas de captura.

### Hyperion.ng ou HyperHDR (Windows, Linux, Mac)
1. Instale e abra a interface web (`http://localhost:8090`).
2. **Configuração → Hardware de LED:**
   - Tipo de controlador: **adalight**
   - Porta: COM3, `/dev/ttyUSB0` etc.
   - Baud rate: **115200**
3. **Layout:** informe os LEDs de cada lado, o canto inicial e o sentido.
4. **Captura:** ative a captura de tela (*Screen capture*).

## Problemas comuns

| Sintoma | Causa provável |
|---|---|
| Nada acende, nem no teste inicial | GND não está em comum, a seta da fita está invertida ou o `DATA_PIN` está errado |
| Teste funciona, mas não reage à tela | Porta COM ou baud rate errados, ou a IDE ainda está usando a porta |
| Cores trocadas | Ajuste o `COLOR_ORDER` |
| Cores no lugar errado da tela | Canto inicial ou sentido errados no layout do software |
| Piscadas ou LEDs aleatórios | Falta o resistor de 330 Ω ou o capacitor, ou o fio de dados está longo |
| Fim da fita amarelado | Queda de tensão: injete 5 V também na outra ponta |
| Tudo apaga depois de 5 s parado | Comportamento normal: é o `TIMEOUT_MS`, sem dados do PC |
