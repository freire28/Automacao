# Orçamento de equipamentos — Plaza Residence
# Preços de referência no varejo brasileiro (ago/2026). Somente automação:
# não inclui TV, split, luminária, tecido de cortina nem mão de obra.

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$xls  = Join-Path $root "Orcamento_Plaza_Residence.xls"
$html = Join-Path (Join-Path (Split-Path $root) "docs") "Orcamento_Plaza_Residence.html"
$nl   = "`n"

function Xml([string]$s) {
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
function HtmlEnc([string]$s) {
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
function Brl([double]$n) { "R$ {0:N2}" -f $n }

$servicoUnit = 110.0
function QtyOf($r) { [int]$r[4] }
function MatOf($r) { [double]$r[5] }
function SrvOf($r) {
  if ([string]$r[6] -eq "software livre") { return 0.0 }
  return $servicoUnit
}
function LineMat($r) { (QtyOf $r) * (MatOf $r) }
function LineSrv($r) { (QtyOf $r) * (SrvOf $r) }
function LineTot($r) { (LineMat $r) + (LineSrv $r) }

# Ambiente, Ponto, Categoria, Equipamento, Qtd, Unitário, Referência, Observação
$apto = @(
  , @("Suíte master", "Luz do teto", "Iluminação", "Relé/dimmer Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "Circuito de teto")
  , @("Suíte master", "Cabeceira", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "Arandela ou fita")
  , @("Suíte master", "Split", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "Split da planta; TV da suíte usa o mesmo IR")
  , @("Suíte master", "TV 52 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV do cliente")
  , @("Suíte master", "Cortina", "Cortina", "Motor tubular Zigbee até 10 kg (Nova Digital)", 1, 430, "Geek Smart / Willstore", "Cortineiro da planta; tecido não incluso")
  , @("Suíte master", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Banho master", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Suíte 1", "Luz do teto", "Iluminação", "Relé/dimmer Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Suíte 1", "Split", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "")
  , @("Suíte 1", "Cortina", "Cortina", "Motor tubular Zigbee até 10 kg (Nova Digital)", 1, 430, "Geek Smart / Willstore", "")
  , @("Suíte 1", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Banho 1", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Suíte 2", "Luz do teto", "Iluminação", "Relé/dimmer Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Suíte 2", "Split", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "")
  , @("Suíte 2", "TV 32 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV do cliente")
  , @("Suíte 2", "Cortina", "Cortina", "Motor tubular Zigbee até 10 kg (Nova Digital)", 1, 430, "Geek Smart / Willstore", "")
  , @("Suíte 2", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Banho 2", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Hall", "Luz do hall", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "Cena Cheguei")
  , @("Hall", "Porta de entrada", "Sensor", "Sensor magnético Zigbee (Aqara T1 ou similar)", 1, 90, "Aqara T1 ~R$ 97", "Acende hall ao abrir")
  , @("Lavabo", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Living", "Luz geral", "Iluminação", "Dimmer Wi-Fi (Shelly Dimmer / equivalente)", 1, 220, "média varejo", "")
  , @("Living", "Fita LED da TV", "Iluminação", "Controlador LED RGB/CCT Zigbee", 1, 160, "média varejo", "Painel da TV 65 pol")
  , @("Living", "Split", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "TV 65 pol usa o mesmo IR")
  , @("Living", "TV 65 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV do cliente")
  , @("Living", "Cortina", "Cortina", "Motor tubular Zigbee até 10 kg (Nova Digital)", 1, 430, "Geek Smart / Willstore", "")
  , @("Living", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Jantar", "Pendentes", "Iluminação", "Dimmer Wi-Fi (Shelly Dimmer / equivalente)", 1, 220, "média varejo", "Cena Jantar")
  , @("Cozinha", "Luz geral", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Cozinha", "Bancada", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Cozinha", "Coifa", "Equipamento", "Relé 16A (Shelly Plus 1 / 1PM)", 1, 230, "média varejo 16A", "Coifa da planta")
  , @("Cozinha", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Sacada gourmet", "Luz da sacada", "Iluminação", "Relé 8A + caixa de passagem IP65", 1, 220, "relé + caixa", "")
  , @("Sacada gourmet", "Cervejeira", "Equipamento", "Relé 8A na tomada da cervejeira", 1, 180, "4Tronics ago/2026", "Cervejeira da planta")
  , @("Lavanderia", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Lavanderia", "Vazamento", "Sensor", "Sensor de vazamento Zigbee (piso)", 1, 95, "média varejo", "Alerta no HA")
  , @("Área técnica", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Área técnica", "Aquecedor", "Equipamento", "Relé 16A (Shelly Plus 1); contator se carga >16A", 1, 230, "média varejo 16A", "Aquecedor da planta")
  , @("Unidade", "Central da unidade", "Infraestrutura", "Mini PC N100 + SSD 256 GB (Home Assistant OS)", 1, 1890, "média Mini PC N100", "Pode ser o HA do prédio")
  , @("Unidade", "Coordenador Zigbee", "Infraestrutura", "Dongle Zigbee USB (Sonoff ZBDongle-E)", 1, 190, "média varejo", "Necessário para sensores e cortinas")
  , @("Unidade", "Broker MQTT", "Infraestrutura", "Mosquitto (add-on do Home Assistant)", 1, 0, "software livre", "")
  , @("Unidade", "Painel da unidade", "Infraestrutura", "Tablet 10 pol Android para o dashboard", 1, 999, "media tablet 10 pol 2026", "")
  , @("Unidade", "Quadro de automação", "Infraestrutura", "Quadro DIN, fonte 12 V, bornes e identificadores", 1, 480, "material elétrico", "Junto ao QM da unidade")
)

$comum = @(
  , @("Piscina", "Luz do perímetro", "Iluminação", "Relé 16A + contator 25 A (área molhada)", 1, 320, "relé + Schneider/WEG", "IP65")
  , @("Piscina", "Luz subaquática", "Iluminação", "Relé 16A + contator / driver da luminária", 1, 320, "relé + contator", "Circuito dedicado")
  , @("Piscina", "Presença", "Sensor", "Sensor presença externo IP65 (PIR/mmWave)", 1, 190, "média sensor IP65", "")
  , @("Solário", "Luz do solário", "Iluminação", "Relé 8A + caixa IP65", 1, 220, "relé + caixa", "")
  , @("SPA", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Banhos da piscina", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "Masc. e fem. no mesmo circuito")
  , @("Hall da piscina", "Luz do hall", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Hall da piscina", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Lounge da piscina", "Luz do lounge", "Iluminação", "Dimmer Wi-Fi (Shelly Dimmer / equivalente)", 1, 220, "média varejo", "")
  , @("Sports Bar", "Luz", "Iluminação", "Dimmer Wi-Fi (Shelly Dimmer / equivalente)", 1, 220, "média varejo", "")
  , @("Sports Bar", "Ar-condicionado", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "Ou interface do VRF")
  , @("Sports Bar", "TV 42 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV da planta")
  , @("Sports Bar", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Varanda Sports Bar", "Luz da varanda", "Iluminação", "Relé 8A + caixa IP65", 1, 220, "relé + caixa", "")
  , @("Brinquedoteca", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Brinquedoteca", "Ar-condicionado", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "")
  , @("Game Space", "Luz", "Iluminação", "Dimmer Wi-Fi (Shelly Dimmer / equivalente)", 1, 220, "média varejo", "")
  , @("Game Space", "Ar-condicionado", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "")
  , @("Game Space", "TV 58 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV da planta")
  , @("Quadra", "Luz da quadra", "Iluminação", "Relé 16A + contator 40 A (refletor)", 1, 420, "relé + contator 40A", "Carga alta")
  , @("Playground", "Luz do playground", "Iluminação", "Relé 8A + caixa IP65", 1, 220, "relé + caixa", "")
  , @("Gourmet", "Luz", "Iluminação", "Dimmer Wi-Fi (Shelly Dimmer / equivalente)", 1, 220, "média varejo", "")
  , @("Gourmet", "Ar-condicionado", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "Ou interface do VRF")
  , @("Gourmet", "TV 42 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV da planta")
  , @("Gourmet", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Cozinha de apoio", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Cozinha de apoio", "Coifa / cooktop", "Equipamento", "Relé 16A (Shelly Plus 1 / 1PM)", 1, 230, "média varejo 16A", "")
  , @("Cozinha de apoio", "Máquina de gelo", "Equipamento", "Relé 16A na tomada da máquina", 1, 230, "média varejo 16A", "")
  , @("Varanda gourmet", "Luz da varanda", "Iluminação", "Relé 8A + caixa IP65", 1, 220, "relé + caixa", "")
  , @("Fitness", "Luz", "Iluminação", "Relé Wi-Fi 8A (Shelly 1 Mini Gen4)", 1, 180, "4Tronics ago/2026", "")
  , @("Fitness", "Ar-condicionado", "Clima", "Emissor IR Wi-Fi Broadlink RM4 Mini", 1, 110, "varejo BR R$ 80 a 120", "")
  , @("Fitness", "Presença", "Sensor", "Sensor presença mmWave Zigbee", 1, 150, "media varejo R$ 100 a 199", "")
  , @("Varanda Wellness", "Luz da varanda", "Iluminação", "Relé 8A + caixa IP65", 1, 220, "relé + caixa", "")
  , @("Varanda Wellness", "Lareira", "Equipamento", "Relé 8A / interface da lareira", 1, 180, "4Tronics ago/2026", "Conforme fabricante")
  , @("Varanda Wellness", "Irrigação da horta", "Equipamento", "Válvula solenoide 24 V + relé + fonte", 1, 280, "válvula + relé", "")
  , @("Piscina privativa", "Luz da piscina", "Iluminação", "Relé 16A + driver área molhada", 1, 320, "relé + driver", "")
  , @("Piscina privativa", "TV 42 pol", "Mídia", "Integração smart TV / mesmo IR do ambiente", 1, 0, "sem hardware extra", "TV da planta")
  , @("Áreas comuns", "Central do condomínio", "Infraestrutura", "Mini PC N100 + SSD 256 GB (Home Assistant OS)", 1, 1890, "média Mini PC N100", "Pode ser a mesma do prédio")
  , @("Áreas comuns", "Coordenador Zigbee", "Infraestrutura", "Dongle Zigbee USB (Sonoff ZBDongle-E)", 1, 190, "média varejo", "")
  , @("Áreas comuns", "Broker MQTT", "Infraestrutura", "Mosquitto (add-on do Home Assistant)", 1, 0, "software livre", "")
  , @("Áreas comuns", "Painel da portaria", "Infraestrutura", "Tablet 10 ou 15 pol para o dashboard Plaza", 1, 1499, "media tablet 10-15 pol 2026", "")
  , @("Áreas comuns", "Quadro de automação", "Infraestrutura", "Quadro DIN, fonte 12/24 V, contatores e bornes", 1, 980, "material elétrico", "Próximo ao QM do lazer")
)

function Sum-Mat($rows) {
  $t = 0.0
  foreach ($r in $rows) { $t += LineMat $r }
  $t
}
function Sum-Srv($rows) {
  $t = 0.0
  foreach ($r in $rows) { $t += LineSrv $r }
  $t
}
function Sum-Cat($rows, $cat) {
  $q = 0
  $mat = 0.0
  $srv = 0.0
  foreach ($r in $rows) {
    if ($r[2] -eq $cat) {
      $q += QtyOf $r
      $mat += LineMat $r
      $srv += LineSrv $r
    }
  }
  ,@($q, $mat, $srv, ($mat + $srv))
}

$matApto  = Sum-Mat $apto
$srvApto  = Sum-Srv $apto
$totApto  = $matApto + $srvApto
$matComum = Sum-Mat $comum
$srvComum = Sum-Srv $comum
$totComum = $matComum + $srvComum
$matGeral = $matApto + $matComum
$srvGeral = $srvApto + $srvComum
$totGeral = $matGeral + $srvGeral
$reserva  = [math]::Round($matGeral * 0.10, 2)
$frete    = [math]::Round($matGeral * 0.05, 2)
$totMais  = $totGeral + $reserva + $frete

$cats = @("Iluminação", "Clima", "Mídia", "Cortina", "Sensor", "Equipamento", "Infraestrutura")
$resumo = @()
foreach ($c in $cats) {
  $a = Sum-Cat $apto $c
  $b = Sum-Cat $comum $c
  $resumo += , @($c, $a[0], $a[1], $a[2], $b[0], $b[1], $b[2], ($a[3] + $b[3]))
}

# Compra consolidada por equipamento
$buy = @{}
function Add-Buy($rows, $escopo) {
  foreach ($r in $rows) {
    $key = [string]$r[3]
    if (-not $buy.ContainsKey($key)) {
      $buy[$key] = [pscustomobject]@{
        Equipamento = $key
        Categoria   = [string]$r[2]
        Unitario    = [double]$r[5]
        Servico     = SrvOf $r
        Apto        = 0
        Comum       = 0
        Ref         = [string]$r[6]
      }
    }
    if ($escopo -eq "apto") { $buy[$key].Apto += [int]$r[4] }
    else { $buy[$key].Comum += [int]$r[4] }
  }
}
Add-Buy $apto "apto"
Add-Buy $comum "comum"
$compra = $buy.Values | Sort-Object Categoria, Equipamento

# SpreadsheetML
function CellText($v, $style) {
  $st = if ($style) { " ss:StyleID=`"$style`"" } else { "" }
  "<Cell$st><Data ss:Type=`"String`">$(Xml ([string]$v))</Data></Cell>"
}
function CellNum($v, $style) {
  $st = if ($style) { " ss:StyleID=`"$style`"" } else { "" }
  $n = [string]([double]$v)
  "<Cell$st><Data ss:Type=`"Number`">$n</Data></Cell>"
}
function RowXml($cells) { "   <Row>$cells</Row>$nl" }

function SheetDetalhe([string]$name, $rows, [double]$mat, [double]$srv, [double]$total) {
  $body = RowXml (
    (CellText "Ambiente" "Header") + (CellText "Ponto" "Header") + (CellText "Categoria" "Header") +
    (CellText "Equipamento sugerido" "Header") + (CellText "Qtd" "Header") + (CellText "Material (R$)" "Header") +
    (CellText "Serviço (R$)" "Header") + (CellText "Total (R$)" "Header") + (CellText "Observação" "Header")
  )
  foreach ($r in $rows) {
    $lm = LineMat $r
    $ls = LineSrv $r
    $lt = LineTot $r
    $body += RowXml (
      (CellText $r[0]) + (CellText $r[1]) + (CellText $r[2]) + (CellText $r[3]) +
      (CellNum (QtyOf $r) "Center") + (CellNum $lm "Money") + (CellNum $ls "Money") +
      (CellNum $lt "Money") + (CellText $r[7])
    )
  }
  $body += RowXml (
    (CellText "TOTAL" "Total") + (CellText "" "Total") + (CellText "" "Total") + (CellText "" "Total") +
    (CellText "" "Total") + (CellNum $mat "TotalMoney") + (CellNum $srv "TotalMoney") +
    (CellNum $total "TotalMoney") + (CellText "" "Total")
  )
  @"
 <Worksheet ss:Name="$(Xml $name)">
  <Table>
   <Column ss:Width="130"/>
   <Column ss:Width="130"/>
   <Column ss:Width="100"/>
   <Column ss:Width="320"/>
   <Column ss:Width="40"/>
   <Column ss:Width="95"/>
   <Column ss:Width="95"/>
   <Column ss:Width="95"/>
   <Column ss:Width="200"/>
$body  </Table>
  <WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel">
   <FreezePanes/><FrozenNoSplit/><SplitHorizontal>1</SplitHorizontal><TopRowBottomPane>1</TopRowBottomPane>
  </WorksheetOptions>
 </Worksheet>
"@
}

$resumoBody = RowXml (
  (CellText "Categoria" "Header") + (CellText "Qtd apto" "Header") + (CellText "Material apto" "Header") +
  (CellText "Serviço apto" "Header") + (CellText "Qtd comum" "Header") + (CellText "Material comum" "Header") +
  (CellText "Serviço comum" "Header") + (CellText "Total (R$)" "Header")
)
foreach ($r in $resumo) {
  $resumoBody += RowXml (
    (CellText $r[0]) + (CellNum $r[1] "Center") + (CellNum $r[2] "Money") + (CellNum $r[3] "Money") +
    (CellNum $r[4] "Center") + (CellNum $r[5] "Money") + (CellNum $r[6] "Money") + (CellNum $r[7] "Money")
  )
}
$resumoBody += RowXml (
  (CellText "Subtotal" "Total") + (CellText "" "Total") + (CellNum $matApto "TotalMoney") +
  (CellNum $srvApto "TotalMoney") + (CellText "" "Total") + (CellNum $matComum "TotalMoney") +
  (CellNum $srvComum "TotalMoney") + (CellNum $totGeral "TotalMoney")
)
$resumoBody += RowXml ((CellText "Material") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellNum $matGeral "Money"))
$resumoBody += RowXml ((CellText "Serviço (R$ 110 / equipamento)") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellNum $srvGeral "Money"))
$resumoBody += RowXml ((CellText "Reserva técnica 10% (material)") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellNum $reserva "Money"))
$resumoBody += RowXml ((CellText "Frete estimado 5% (material)") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellText "") + (CellNum $frete "Money"))
$resumoBody += RowXml (
  (CellText "TOTAL COM RESERVA E FRETE" "Total") + (CellText "" "Total") + (CellText "" "Total") +
  (CellText "" "Total") + (CellText "" "Total") + (CellText "" "Total") + (CellText "" "Total") +
  (CellNum $totMais "TotalMoney")
)

$compraBody = RowXml (
  (CellText "Categoria" "Header") + (CellText "Equipamento" "Header") + (CellText "Qtd apto" "Header") +
  (CellText "Qtd comum" "Header") + (CellText "Qtd total" "Header") + (CellText "Material un." "Header") +
  (CellText "Serviço un." "Header") + (CellText "Total (R$)" "Header") + (CellText "Referência" "Header")
)
foreach ($c in $compra) {
  $q = $c.Apto + $c.Comum
  $line = $q * ($c.Unitario + $c.Servico)
  $compraBody += RowXml (
    (CellText $c.Categoria) + (CellText $c.Equipamento) + (CellNum $c.Apto "Center") +
    (CellNum $c.Comum "Center") + (CellNum $q "Center") + (CellNum $c.Unitario "Money") +
    (CellNum $c.Servico "Money") + (CellNum $line "Money") + (CellText $c.Ref)
  )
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
   <Alignment ss:Vertical="Center" ss:WrapText="1"/>
  </Style>
  <Style ss:ID="Money">
   <NumberFormat ss:Format="&quot;R$&quot;\#,##0.00"/>
  </Style>
  <Style ss:ID="Zero">
   <Font ss:Color="#6B7280"/>
   <NumberFormat ss:Format="&quot;R$&quot;\#,##0.00"/>
  </Style>
  <Style ss:ID="Center">
   <Alignment ss:Horizontal="Center"/>
  </Style>
  <Style ss:ID="Total">
   <Font ss:Bold="1"/>
   <Interior ss:Color="#E8F0EF" ss:Pattern="Solid"/>
  </Style>
  <Style ss:ID="TotalMoney">
   <Font ss:Bold="1"/>
   <Interior ss:Color="#E8F0EF" ss:Pattern="Solid"/>
   <NumberFormat ss:Format="&quot;R$&quot;\#,##0.00"/>
  </Style>
 </Styles>
$(SheetDetalhe "Apartamento Tipo 01" $apto $matApto $srvApto $totApto)
$(SheetDetalhe "Areas comuns" $comum $matComum $srvComum $totComum)
 <Worksheet ss:Name="Resumo">
  <Table>
   <Column ss:Width="200"/>
   <Column ss:Width="70"/>
   <Column ss:Width="100"/>
   <Column ss:Width="100"/>
   <Column ss:Width="80"/>
   <Column ss:Width="110"/>
   <Column ss:Width="110"/>
   <Column ss:Width="110"/>
$resumoBody  </Table>
 </Worksheet>
 <Worksheet ss:Name="Lista de compra">
  <Table>
   <Column ss:Width="110"/>
   <Column ss:Width="360"/>
   <Column ss:Width="70"/>
   <Column ss:Width="80"/>
   <Column ss:Width="70"/>
   <Column ss:Width="95"/>
   <Column ss:Width="95"/>
   <Column ss:Width="110"/>
   <Column ss:Width="200"/>
$compraBody  </Table>
  <WorksheetOptions xmlns="urn:schemas-microsoft-com:office:excel">
   <FreezePanes/><FrozenNoSplit/><SplitHorizontal>1</SplitHorizontal><TopRowBottomPane>1</TopRowBottomPane>
  </WorksheetOptions>
 </Worksheet>
</Workbook>
"@

$utf8 = New-Object System.Text.UTF8Encoding $true
[System.IO.File]::WriteAllText($xls, $xml.Replace("`r`n", $nl).Replace("`r", $nl), $utf8)

function RowsHtml($rows) {
  $sb = New-Object System.Text.StringBuilder
  foreach ($r in $rows) {
    [void]$sb.Append("<tr><td>$(HtmlEnc $r[0])</td><td>$(HtmlEnc $r[1])</td><td>$(HtmlEnc $r[3])</td><td class=`"n`">$(QtyOf $r)</td><td class=`"n`">$(Brl (LineMat $r))</td><td class=`"n`">$(Brl (LineSrv $r))</td><td class=`"n`">$(Brl (LineTot $r))</td></tr>")
  }
  $sb.ToString()
}

$resumoHtml = ""
foreach ($r in $resumo) {
  $resumoHtml += "<tr><td>$(HtmlEnc $r[0])</td><td class=`"n`">$($r[1])</td><td class=`"n`">$(Brl $r[2])</td><td class=`"n`">$(Brl $r[3])</td><td class=`"n`">$($r[4])</td><td class=`"n`">$(Brl $r[5])</td><td class=`"n`">$(Brl $r[6])</td><td class=`"n`">$(Brl $r[7])</td></tr>"
}

$htmlDoc = @"
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
  <title>Or&#231;amento de equipamentos - Plaza Residence</title>
  <style>
    @page { size: A4; margin: 32mm 16mm 48mm 16mm; }
    :root { --ink:#1a1f24; --muted:#4b5560; --line:#c9d0d6; --teal:#2f6f6b; --gold:#b07a32; --bg:#f4f6f7; }
    * { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; }
    body { font-family: "Segoe UI", Calibri, Arial, sans-serif; color: var(--ink); font-size: 10.5pt; line-height: 1.4; }
    h1, h2 { color: var(--teal); page-break-after: avoid; }
    h1 { font-size: 22pt; margin: 0 0 8px; }
    h2 { font-size: 14pt; border-bottom: 2px solid var(--teal); padding-bottom: 4px; margin-top: 26px; }
    .badge { display: inline-block; background: var(--teal); color: #fff; padding: 4px 10px; font-size: 9pt; letter-spacing: .08em; text-transform: uppercase; }
    .meta { color: var(--muted); font-size: 10.5pt; }
    table { width: 100%; border-collapse: collapse; margin: 10px 0 16px; font-size: 8.6pt; }
    th, td { border: 1px solid var(--line); padding: 4px 6px; vertical-align: top; }
    th { background: var(--teal); color: #fff; text-align: left; }
    td.n, th.n { text-align: right; white-space: nowrap; }
    tr.zero td { color: #6b7280; }
    tfoot td { font-weight: 700; background: #e8f0ef; }
    .cards { display: flex; gap: 10px; margin: 14px 0 6px; }
    .card { flex: 1; background: var(--bg); border-top: 4px solid var(--teal); padding: 10px 12px; }
    .card.gold { border-top-color: var(--gold); }
    .card b { display: block; font-size: 14pt; color: var(--teal); margin-top: 4px; }
    .note { background: var(--bg); border-left: 4px solid var(--gold); padding: 8px 12px; margin: 12px 0; font-size: 10pt; }
    .footer-note { color: var(--muted); font-size: 9pt; }
    tr { page-break-inside: avoid; }
    .letterhead { position: fixed; top: 0; left: 0; width: 210mm; height: 297mm; z-index: -1; }
    .letterhead img { width: 210mm; height: 297mm; display: block; }
  </style>
</head>
<body>
  <div class="letterhead"><img src="tdm-letterhead.jpg" alt="" /></div>
  <section>
    <div>
      <h1>Orçamento de equipamentos<br>Plaza Residence</h1>
      <p class="meta">
        Edifício Plaza Residence<br>
        R. Benjamin Braga Filho, 230 — Centro, Apucarana / PR<br>
        Cliente: DR Engenharia · Layout: Archi.Lab AI001<br>
        Referência de preços: varejo brasileiro, agosto de 2026
      </p>
      <p><b>Escopo:</b> 1× Apartamento Tipo 01 + Áreas comuns (pavimento de lazer).</p>
      <div class="cards">
        <div class="card"><span>Apartamento Tipo 01</span><b>$(Brl $totApto)</b></div>
        <div class="card"><span>Áreas comuns</span><b>$(Brl $totComum)</b></div>
        <div class="card gold"><span>Material + serviço</span><b>$(Brl $totGeral)</b></div>
      </div>
      <p class="meta">Material $(Brl $matGeral) + serviço R$ 110/equipamento $(Brl $srvGeral). Com reserva 10% e frete 5% sobre o material: <b>$(Brl $totMais)</b></p>
    </div>
    <div class="note">
      <b>O que entra neste orçamento.</b> Hardware de automação e serviço de instalação/configuração de R$ 110,00 por equipamento.
      Não entram TV, split, luminária, tecido de cortina, eletrodomésticos nem cabeamento estrutural.
      Home Assistant e MQTT são software livre (sem serviço). Integração de TV smart usa o IR do ambiente e cobra só o serviço.
    </div>
    <p class="footer-note">Validade sugerida: 30 dias. Valores unitários sujeitos a variação de estoque e câmbio. Marcas citadas são referência de equivalência, não restrição de compra.</p>
  </section>

  <h2>1. Resumo por categoria</h2>
  <table>
    <thead>
      <tr><th>Categoria</th><th class="n">Qtd apto</th><th class="n">Material apto</th><th class="n">Serv. apto</th><th class="n">Qtd comum</th><th class="n">Material comum</th><th class="n">Serv. comum</th><th class="n">Total</th></tr>
    </thead>
    <tbody>$resumoHtml</tbody>
    <tfoot>
      <tr><td>Subtotal</td><td></td><td class="n">$(Brl $matApto)</td><td class="n">$(Brl $srvApto)</td><td></td><td class="n">$(Brl $matComum)</td><td class="n">$(Brl $srvComum)</td><td class="n">$(Brl $totGeral)</td></tr>
      <tr><td colspan="7">Reserva técnica 10% (material)</td><td class="n">$(Brl $reserva)</td></tr>
      <tr><td colspan="7">Frete estimado 5% (material)</td><td class="n">$(Brl $frete)</td></tr>
      <tr><td colspan="7">Total com reserva e frete</td><td class="n">$(Brl $totMais)</td></tr>
    </tfoot>
  </table>

  <h2>2. Apartamento Tipo 01 — por ponto</h2>
  <table>
    <thead>
      <tr><th>Ambiente</th><th>Ponto</th><th>Equipamento</th><th class="n">Qtd</th><th class="n">Material</th><th class="n">Serviço</th><th class="n">Total</th></tr>
    </thead>
    <tbody>$(RowsHtml $apto)</tbody>
    <tfoot><tr><td colspan="4">Total Apartamento Tipo 01</td><td class="n">$(Brl $matApto)</td><td class="n">$(Brl $srvApto)</td><td class="n">$(Brl $totApto)</td></tr></tfoot>
  </table>
  <p class="meta">Para N unidades iguais, multiplique $(Brl $totApto) por N. Se o apartamento usar o Home Assistant do prédio, retire o Mini PC (R$ 1.890,00) e o dongle Zigbee só se a malha do condomínio alcançar a unidade.</p>

  <h2>3. Áreas comuns — por ponto</h2>
  <table>
    <thead>
      <tr><th>Ambiente</th><th>Ponto</th><th>Equipamento</th><th class="n">Qtd</th><th class="n">Material</th><th class="n">Serviço</th><th class="n">Total</th></tr>
    </thead>
    <tbody>$(RowsHtml $comum)</tbody>
    <tfoot><tr><td colspan="4">Total áreas comuns</td><td class="n">$(Brl $matComum)</td><td class="n">$(Brl $srvComum)</td><td class="n">$(Brl $totComum)</td></tr></tfoot>
  </table>

  <h2>4. Premissas de preço</h2>
  <ul>
    <li>Relé 8A Shelly 1 Mini Gen4: R$ 180,00 (4Tronics, ago/2026).</li>
    <li>Relé 16A (Shelly Plus 1 / equivalente): R$ 230,00. Dimmer: R$ 220,00. Relé + caixa IP65: R$ 220,00.</li>
    <li>Contator + relé de comando: R$ 320,00 (25 A) e R$ 420,00 (40 A, quadra).</li>
    <li>Broadlink RM4 Mini: R$ 110,00. Motor de cortina Zigbee 10 kg: R$ 430,00.</li>
    <li>Sensor mmWave: R$ 150,00 (faixa R$ 100 a 199). Sensor de porta: R$ 90,00. Vazamento: R$ 95,00. Presenca IP65: R$ 190,00.</li>
    <li>Mini PC N100 + SSD: R$ 1.890,00. Dongle Zigbee: R$ 190,00. Tablet 10 pol: R$ 999,00. Tablet portaria: R$ 1.499,00.</li>
    <li>Serviço de instalação e configuração: R$ 110,00 por equipamento (exceto software livre).</li>
    <li>Eletrodutos, cabos de força e luminárias ficam fora deste documento (ver memorial de instalação).</li>
  </ul>
  <p class="footer-note">Gerado a partir de planilhas/gerar-orcamento.ps1 · Plaza Residence · ago/2026</p>
</body>
</html>
"@

[System.IO.File]::WriteAllText($html, $htmlDoc.Replace("`r`n", $nl).Replace("`r", $nl), $utf8)

$docsDir = Split-Path $html
$template = Join-Path $docsDir "template.docx"
$letterhead = Join-Path $docsDir "tdm-letterhead.jpg"
$docxOut = Join-Path $docsDir "Orcamento_Plaza_Residence.docx"
$pdfOut = Join-Path $docsDir "Orcamento_Plaza_Residence.pdf"

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($template)
try {
  $entry = $zip.GetEntry("word/media/image1.jpg")
  $src = $entry.Open()
  $dst = [System.IO.File]::Create($letterhead)
  $src.CopyTo($dst)
  $dst.Close()
  $src.Close()
} finally {
  $zip.Dispose()
}

function Wt([string]$s) {
  $t = Xml $s
  "<w:p><w:pPr><w:spacing w:after=`"80`"/></w:pPr><w:r><w:rPr><w:sz w:val=`"20`"/></w:rPr><w:t xml:space=`"preserve`">$t</w:t></w:r></w:p>"
}
function Wh([string]$s, [int]$sz = 32) {
  $t = Xml $s
  "<w:p><w:pPr><w:spacing w:before=`"200`" w:after=`"120`"/></w:pPr><w:r><w:rPr><w:b/><w:sz w:val=`"$sz`"/><w:color w:val=`"2A2540`"/></w:rPr><w:t xml:space=`"preserve`">$t</w:t></w:r></w:p>"
}
function Wcell([string]$s, [switch]$head, [switch]$num, [switch]$tot) {
  $fill = if ($head) { "2A2540" } elseif ($tot) { "E8E6EE" } else { "" }
  $color = if ($head) { "FFFFFF" } else { "1A1F24" }
  $bold = if ($head -or $tot) { "<w:b/>" } else { "" }
  $align = if ($num) { "<w:jc w:val=`"right`"/>" } else { "" }
  $shd = if ($fill) { "<w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"$fill`"/>" } else { "" }
  $t = Xml $s
  "<w:tc><w:tcPr>$shd<w:tcMar><w:top w:w=`"40`" w:type=`"dxa`"/><w:left w:w=`"60`" w:type=`"dxa`"/><w:bottom w:w=`"40`" w:type=`"dxa`"/><w:right w:w=`"60`" w:type=`"dxa`"/></w:tcMar></w:tcPr><w:p><w:pPr>$align</w:pPr><w:r><w:rPr>$bold<w:sz w:val=`"16`"/><w:color w:val=`"$color`"/></w:rPr><w:t xml:space=`"preserve`">$t</w:t></w:r></w:p></w:tc>"
}
function Wtbl($header, $rows) {
  $grid = ($header | ForEach-Object { "<w:gridCol w:w=`"1200`"/>" }) -join ""
  $trh = "<w:tr>" + (($header | ForEach-Object { Wcell $_ -head -num:($_.Length -lt 18 -and $_ -match "Qtd|Material|Serv|Total|un") }) -join "") + "</w:tr>"
  $trs = ""
  foreach ($row in $rows) {
    $cells = ""
    $i = 0
    foreach ($c in $row) {
      $isNum = $i -gt 0 -and ([string]$c -match "^R\$|^\d")
      $cells += Wcell ([string]$c) -num:$isNum
      $i++
    }
    $trs += "<w:tr>$cells</w:tr>"
  }
  @"
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="5000" w:type="pct"/>
    <w:tblBorders>
      <w:top w:val="single" w:sz="4" w:space="0" w:color="C9D0D6"/>
      <w:left w:val="single" w:sz="4" w:space="0" w:color="C9D0D6"/>
      <w:bottom w:val="single" w:sz="4" w:space="0" w:color="C9D0D6"/>
      <w:right w:val="single" w:sz="4" w:space="0" w:color="C9D0D6"/>
      <w:insideH w:val="single" w:sz="4" w:space="0" w:color="C9D0D6"/>
      <w:insideV w:val="single" w:sz="4" w:space="0" w:color="C9D0D6"/>
    </w:tblBorders>
    <w:tblLook w:val="04A0" w:firstRow="1"/>
  </w:tblPr>
  <w:tblGrid>$grid</w:tblGrid>
  $trh$trs
</w:tbl>
<w:p/>
"@
}

$detApto = @()
foreach ($r in $apto) {
  $detApto += , @($r[0], $r[1], $r[3], [string](QtyOf $r), (Brl (LineMat $r)), (Brl (LineSrv $r)), (Brl (LineTot $r)))
}
$detApto += , @("TOTAL", "", "", "", (Brl $matApto), (Brl $srvApto), (Brl $totApto))
$detComum = @()
foreach ($r in $comum) {
  $detComum += , @($r[0], $r[1], $r[3], [string](QtyOf $r), (Brl (LineMat $r)), (Brl (LineSrv $r)), (Brl (LineTot $r)))
}
$detComum += , @("TOTAL", "", "", "", (Brl $matComum), (Brl $srvComum), (Brl $totComum))
$detResumo = @()
foreach ($r in $resumo) {
  $detResumo += , @($r[0], [string]$r[1], (Brl $r[2]), (Brl $r[3]), [string]$r[4], (Brl $r[5]), (Brl $r[6]), (Brl $r[7]))
}
$detResumo += , @("TOTAL", "", (Brl $matApto), (Brl $srvApto), "", (Brl $matComum), (Brl $srvComum), (Brl $totGeral))

$bodyXml = (
  (Wh "Orcamento de equipamentos" 36) +
  (Wh "Plaza Residence" 28) +
  (Wt "Edificio Plaza Residence — R. Benjamin Braga Filho, 230 — Centro, Apucarana / PR") +
  (Wt "Cliente: DR Engenharia  |  Layout: Archi.Lab AI001  |  Ago/2026") +
  (Wt ("Escopo: 1x Apartamento Tipo 01 + Areas comuns. Material " + (Brl $matGeral) + " + servico R$ 110/equipamento " + (Brl $srvGeral) + " = " + (Brl $totGeral) + ".")) +
  (Wt ("Reserva 10% e frete 5% sobre o material: " + (Brl $totMais) + ".")) +
  (Wh "1. Resumo por categoria" 24) +
  (Wtbl @("Categoria","Qtd apto","Material apto","Serv. apto","Qtd comum","Material comum","Serv. comum","Total") $detResumo) +
  (Wh "2. Apartamento Tipo 01" 24) +
  (Wtbl @("Ambiente","Ponto","Equipamento","Qtd","Material","Servico","Total") $detApto) +
  (Wh "3. Areas comuns" 24) +
  (Wtbl @("Ambiente","Ponto","Equipamento","Qtd","Material","Servico","Total") $detComum) +
  (Wh "4. Premissas" 24) +
  (Wt "Servico de instalacao e configuracao: R$ 110,00 por equipamento (exceto software livre).") +
  (Wt "Nao incluem TV, split, luminaria, tecido de cortina, eletrodomesticos nem cabeamento estrutural.") +
  (Wt "Validade sugerida: 30 dias. Marcas citadas sao referencia de equivalencia.")
)

# Acentos no corpo do Word (o XML do docx e UTF-8).
$bodyXml = $bodyXml.Replace("Orcamento", "Orçamento").Replace("Edificio", "Edifício")
$bodyXml = $bodyXml.Replace("Areas comuns", "Áreas comuns").Replace("servico", "serviço").Replace("Servico", "Serviço")
$bodyXml = $bodyXml.Replace("instalacao", "instalação").Replace("configuracao", "configuração")
$bodyXml = $bodyXml.Replace("Nao incluem", "Não incluem").Replace("luminaria", "luminária")
$bodyXml = $bodyXml.Replace("eletrodomesticos", "eletrodomésticos").Replace("sao referencia", "são referência")
$bodyXml = $bodyXml.Replace("equivalencia", "equivalência")

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas" xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml" mc:Ignorable="w14">
<w:body>
$bodyXml
<w:sectPr>
  <w:headerReference w:type="default" r:id="rId7"/>
  <w:pgSz w:w="11906" w:h="16838" w:code="9"/>
  <w:pgMar w:top="1702" w:right="1134" w:bottom="2790" w:left="1134" w:header="720" w:footer="720" w:gutter="0"/>
  <w:cols w:space="720"/>
  <w:docGrid w:linePitch="360"/>
</w:sectPr>
</w:body>
</w:document>
"@

if (Test-Path -LiteralPath $docxOut) { Remove-Item -LiteralPath $docxOut -Force }
Copy-Item -LiteralPath $template -Destination $docxOut -Force
$docxZip = [System.IO.Compression.ZipFile]::Open($docxOut, [System.IO.Compression.ZipArchiveMode]::Update)
try {
  $old = $docxZip.GetEntry("word/document.xml")
  if ($old) { $old.Delete() }
  $created = $docxZip.CreateEntry("word/document.xml")
  $utf8NoBom = New-Object System.Text.UTF8Encoding $false
  $writer = New-Object System.IO.StreamWriter($created.Open(), $utf8NoBom)
  $writer.Write($documentXml.Replace("`r`n", $nl).Replace("`r", $nl))
  $writer.Close()
} finally {
  $docxZip.Dispose()
}

$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if (-not (Test-Path -LiteralPath $edge)) { $edge = "C:\Program Files\Microsoft\Edge\Application\msedge.exe" }
$uri = ([Uri]$html).AbsoluteUri
if (Test-Path -LiteralPath $pdfOut) { Remove-Item -LiteralPath $pdfOut -Force }
& $edge --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="$pdfOut" $uri
Start-Sleep -Seconds 5

Write-Output "MAT_APTO=$matApto SRV_APTO=$srvApto TOT_APTO=$totApto"
Write-Output "MAT_COMUM=$matComum SRV_COMUM=$srvComum TOT_COMUM=$totComum"
Write-Output "MAT=$matGeral SRV=$srvGeral GERAL=$totGeral MAIS=$totMais"
Write-Output "XLS=$xls"
Write-Output "HTML=$html"
Write-Output "DOCX=$docxOut"
Write-Output "PDF=$pdfOut"
