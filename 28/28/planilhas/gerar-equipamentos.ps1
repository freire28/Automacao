$out = Join-Path $PSScriptRoot "Equipamentos_Plaza_Residence.xls"
$nl = "`n"

function XmlText([string]$s) {
  if ([string]::IsNullOrEmpty($s)) { return "" }
  $sb = New-Object System.Text.StringBuilder
  foreach ($ch in $s.ToCharArray()) {
    $code = [int]$ch
    if ($ch -eq '&') { [void]$sb.Append("&amp;") }
    elseif ($ch -eq '<') { [void]$sb.Append("&lt;") }
    elseif ($ch -eq '>') { [void]$sb.Append("&gt;") }
    elseif ($ch -eq '"') { [void]$sb.Append("&quot;") }
    elseif ($code -gt 127) { [void]$sb.Append("&#$code;") }
    else { [void]$sb.Append($ch) }
  }
  $sb.ToString()
}

function C([string]$t, [string]$style = "") {
  $safe = XmlText $t
  $sid = if ($style) { " ss:StyleID=`"$style`"" } else { "" }
  $num = $t -match '^\d+$'
  $type = if ($num) { "Number" } else { "String" }
  "<Cell$sid><Data ss:Type=`"$type`">$safe</Data></Cell>"
}

function Row([string[]]$cells, [string]$style = "") {
  $inner = ($cells | ForEach-Object { C $_ $style }) -join ""
  "<Row>$inner</Row>"
}

$header = @("Ambiente", "Ponto", "Tipo", "Equipamento sugerido", "Qtd", "Carga (W)", "Observacao")

$apto = @(
  @("Suíte master", "Luz do teto", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "18", "Circuito de teto"),
  @("Suíte master", "Cabeceira", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "8", "Arandela ou fita da cabeceira"),
  @("Suíte master", "Split", "Clima", "Controle IR/Wi-Fi do AC (Broadlink ou integração nativa)", "1", "1200", "Split previsto na planta"),
  @("Suíte master", "TV 52`"", "Mídia", "Integração smart TV ou IR", "1", "90", "TV da suíte master"),
  @("Suíte master", "Cortina", "Cortina", "Motor de cortina + módulo Wi-Fi/Zigbee", "1", "", "Cortineiro previsto na planta"),
  @("Suíte master", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", "Automação e cenas"),
  @("Banho master", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "12", ""),
  @("Suíte 1", "Luz do teto", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "18", ""),
  @("Suíte 1", "Split", "Clima", "Controle IR/Wi-Fi do AC", "1", "900", "Split previsto na planta"),
  @("Suíte 1", "Cortina", "Cortina", "Motor de cortina + módulo", "1", "", ""),
  @("Suíte 1", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Banho 1", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "12", ""),
  @("Suíte 2", "Luz do teto", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "18", ""),
  @("Suíte 2", "Split", "Clima", "Controle IR/Wi-Fi do AC", "1", "750", "Split previsto na planta"),
  @("Suíte 2", "TV 32`"", "Mídia", "Integração smart TV ou IR", "1", "50", "TV da suíte 2"),
  @("Suíte 2", "Cortina", "Cortina", "Motor de cortina + módulo", "1", "", ""),
  @("Suíte 2", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Banho 2", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "12", ""),
  @("Hall", "Luz do hall", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "10", "Cena Cheguei"),
  @("Hall", "Porta de entrada", "Sensor", "Sensor magnético de porta", "1", "", "Acende hall ao abrir"),
  @("Lavabo", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "10", ""),
  @("Living", "Luz geral", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "36", ""),
  @("Living", "Fita LED da TV", "Iluminação", "Controlador LED RGB/CCT Wi-Fi ou Zigbee", "1", "14", "Painel da TV 65`""),
  @("Living", "Split", "Clima", "Controle IR/Wi-Fi do AC", "1", "1800", "Split previsto na planta"),
  @("Living", "TV 65`"", "Mídia", "Integração smart TV ou IR", "1", "110", "TV do living"),
  @("Living", "Cortina", "Cortina", "Motor de cortina + módulo", "1", "", "Cortineiro previsto na planta"),
  @("Living", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Jantar", "Pendentes", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "24", "Cena Jantar"),
  @("Cozinha", "Luz geral", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "24", "Válido para integrada e opção II"),
  @("Cozinha", "Bancada", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "16", "Iluminação de bancada"),
  @("Cozinha", "Coifa", "Equipamento", "Relé 16A para coifa", "1", "90", "Coifa prevista na planta"),
  @("Cozinha", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Sacada gourmet", "Luz da sacada", "Iluminação", "Relé Wi-Fi ou Zigbee IP65 se externo", "1", "18", ""),
  @("Sacada gourmet", "Cervejeira", "Equipamento", "Relé 10A na tomada da cervejeira", "1", "80", "Cervejeira prevista na planta"),
  @("Lavanderia", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "12", ""),
  @("Lavanderia", "Vazamento", "Sensor", "Sensor de vazamento (piso)", "1", "", "Alerta no HA"),
  @("Área técnica", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "10", ""),
  @("Área técnica", "Aquecedor", "Equipamento", "Relé 16A / contator se carga alta", "1", "200", "Aquecedor previsto na planta"),
  @("Unidade", "Central da unidade", "Infraestrutura", "Mini PC ou Raspberry Pi com Home Assistant OS", "1", "", "Pode ser compartilhada com o condomínio"),
  @("Unidade", "Broker MQTT", "Infraestrutura", "Mosquitto (add-on do HA)", "1", "", ""),
  @("Unidade", "Painel", "Infraestrutura", "Tablet 10`"", "1", "", "Dashboard da unidade"),
  @("Unidade", "Quadro de automação", "Infraestrutura", "Quadro com trilho DIN, fonte 12 V e bornes", "1", "", "Junto ao QM da unidade")
)

$comum = @(
  @("Piscina", "Luz do perímetro", "Iluminação", "Relé 16A / contator para carga de área molhada", "1", "180", "IP65"),
  @("Piscina", "Luz subaquática", "Iluminação", "Relé/driver compatível com luminária subaquática", "1", "120", "Circuito dedicado"),
  @("Piscina", "Presença", "Sensor", "Sensor de presença externo IP65", "1", "", ""),
  @("Solário", "Luz do solário", "Iluminação", "Relé Wi-Fi/Zigbee IP65", "1", "80", ""),
  @("SPA", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "48", ""),
  @("Banhos da piscina", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "36", "Masc. e fem."),
  @("Hall da piscina", "Luz do hall", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "40", ""),
  @("Hall da piscina", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Lounge da piscina", "Luz do lounge", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "90", ""),
  @("Sports Bar", "Luz", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "140", ""),
  @("Sports Bar", "Ar-condicionado", "Clima", "Controle IR/Wi-Fi do AC ou VRF", "1", "2400", ""),
  @("Sports Bar", "TV 42`"", "Mídia", "Integração smart TV ou IR", "1", "90", "TV da planta"),
  @("Sports Bar", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Varanda Sports Bar", "Luz da varanda", "Iluminação", "Relé IP65", "1", "70", ""),
  @("Brinquedoteca", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "60", ""),
  @("Brinquedoteca", "Ar-condicionado", "Clima", "Controle IR/Wi-Fi do AC", "1", "900", ""),
  @("Game Space", "Luz", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "72", ""),
  @("Game Space", "Ar-condicionado", "Clima", "Controle IR/Wi-Fi do AC", "1", "1200", ""),
  @("Game Space", "TV 58`"", "Mídia", "Integração smart TV ou IR", "1", "110", "TV da planta"),
  @("Quadra", "Luz da quadra", "Iluminação", "Contator + relé de comando 16A", "1", "400", "Carga alta / refletor"),
  @("Playground", "Luz do playground", "Iluminação", "Relé IP65", "1", "90", ""),
  @("Gourmet", "Luz", "Iluminação", "Relé/dimmer Wi-Fi ou Zigbee", "1", "160", ""),
  @("Gourmet", "Ar-condicionado", "Clima", "Controle IR/Wi-Fi do AC ou VRF", "1", "2400", ""),
  @("Gourmet", "TV 42`"", "Mídia", "Integração smart TV ou IR", "1", "90", "TV da planta"),
  @("Gourmet", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Cozinha de apoio", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "48", ""),
  @("Cozinha de apoio", "Coifa / cooktop", "Equipamento", "Relé 16A para coifa", "1", "90", ""),
  @("Cozinha de apoio", "Máquina de gelo", "Equipamento", "Relé 16A na tomada da máquina", "1", "350", ""),
  @("Varanda gourmet", "Luz da varanda", "Iluminação", "Relé IP65", "1", "80", ""),
  @("Fitness", "Luz", "Iluminação", "Relé Wi-Fi ou Zigbee", "1", "120", ""),
  @("Fitness", "Ar-condicionado", "Clima", "Controle IR/Wi-Fi do AC", "1", "1800", ""),
  @("Fitness", "Presença", "Sensor", "Sensor de presença PIR ou mmWave", "1", "", ""),
  @("Varanda Wellness", "Luz da varanda", "Iluminação", "Relé IP65", "1", "70", ""),
  @("Varanda Wellness", "Lareira", "Equipamento", "Relé / interface da lareira (conforme fabricante)", "1", "60", ""),
  @("Varanda Wellness", "Irrigação da horta", "Equipamento", "Válvula solenoide 24 V + relé", "1", "40", ""),
  @("Piscina privativa", "Luz da piscina", "Iluminação", "Relé/driver para área molhada", "1", "60", ""),
  @("Piscina privativa", "TV 42`"", "Mídia", "Integração smart TV ou IR", "1", "90", "TV da planta"),
  @("Áreas comuns", "Central do condomínio", "Infraestrutura", "Mini PC ou Raspberry Pi com Home Assistant OS", "1", "", "Pode ser a mesma do prédio"),
  @("Áreas comuns", "Broker MQTT", "Infraestrutura", "Mosquitto (add-on do HA)", "1", "", ""),
  @("Áreas comuns", "Painel da portaria", "Infraestrutura", "Tablet 10`" ou 15`"", "1", "", "Dashboard Plaza"),
  @("Áreas comuns", "Quadro de automação", "Infraestrutura", "Quadro DIN, fonte 12/24 V, contatores das áreas externas", "1", "", "Próximo ao QM do lazer")
)

function Count-Tipo($rows, $tipo) {
  ($rows | Where-Object { $_[2] -eq $tipo } | Measure-Object).Count
}

$resumo = @(
  @("Apartamento Tipo 01", "Iluminação (relé/dimmer/LED)", [string](Count-Tipo $apto "Iluminação"), "", "", "", "Por unidade"),
  @("Apartamento Tipo 01", "Controle de split", [string](Count-Tipo $apto "Clima"), "", "", "", "4 splits na planta"),
  @("Apartamento Tipo 01", "Integração de TV", [string](Count-Tipo $apto "Mídia"), "", "", "", "65`" / 52`" / 32`""),
  @("Apartamento Tipo 01", "Motor de cortina", [string](Count-Tipo $apto "Cortina"), "", "", "", ""),
  @("Apartamento Tipo 01", "Sensor (presença/porta/vazamento)", [string](Count-Tipo $apto "Sensor"), "", "", "", ""),
  @("Apartamento Tipo 01", "Relé de equipamento", [string](Count-Tipo $apto "Equipamento"), "", "", "", "Coifa, cervejeira, aquecedor"),
  @("Apartamento Tipo 01", "Infraestrutura", [string](Count-Tipo $apto "Infraestrutura"), "", "", "", ""),
  @("Áreas comuns", "Iluminação (relé/contator)", [string](Count-Tipo $comum "Iluminação"), "", "", "", "Inclui quadra e piscina"),
  @("Áreas comuns", "Controle de ar-condicionado", [string](Count-Tipo $comum "Clima"), "", "", "", ""),
  @("Áreas comuns", "Integração de TV", [string](Count-Tipo $comum "Mídia"), "", "", "", "42`" / 58`" / 42`" / 42`""),
  @("Áreas comuns", "Sensor de presença", [string](Count-Tipo $comum "Sensor"), "", "", "", ""),
  @("Áreas comuns", "Relé de equipamento", [string](Count-Tipo $comum "Equipamento"), "", "", "", "Coifa, gelo, lareira, irrigação"),
  @("Áreas comuns", "Infraestrutura", [string](Count-Tipo $comum "Infraestrutura"), "", "", "", "")
)

function Sheet([string]$name, [object[]]$rows) {
  $body = Row $header "Header"
  foreach ($r in $rows) { $body += Row $r }
  @"
 <Worksheet ss:Name="$name">
  <Table>
   <Column ss:Width="140"/>
   <Column ss:Width="180"/>
   <Column ss:Width="110"/>
   <Column ss:Width="360"/>
   <Column ss:Width="40"/>
   <Column ss:Width="70"/>
   <Column ss:Width="240"/>
   $body
  </Table>
  <WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel">
   <FreezePanes/><FrozenNoSplit/><SplitHorizontal>1</SplitHorizontal><TopRowBottomPane>1</TopRowBottomPane>
  </WorksheetOptions>
 </Worksheet>
"@
}

$xml = @"
<?xml version="1.0" encoding="UTF-8"?>
<?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:o="urn:schemas-microsoft-com:office:office"
 xmlns:x="urn:schemas-microsoft-com:office:excel"
 xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">
 <Styles>
  <Style ss:ID="Header">
   <Font ss:Bold="1" ss:Color="#FFFFFF"/>
   <Interior ss:Color="#2F6F6B" ss:Pattern="Solid"/>
  </Style>
 </Styles>
$(Sheet "Apartamento Tipo 01" $apto)
$(Sheet "Areas comuns" $comum)
$(Sheet "Resumo" $resumo)
</Workbook>
"@

$utf8 = New-Object System.Text.UTF8Encoding $true
[System.IO.File]::WriteAllText($out, $xml.Replace("`r`n", $nl).Replace("`r", $nl), $utf8)
Write-Output $out
