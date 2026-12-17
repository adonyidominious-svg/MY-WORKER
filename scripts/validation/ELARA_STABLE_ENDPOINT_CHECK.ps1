Ã¯Â»Â¿$Root="C:\ELARA"
$State="$Root\state"
$MapPath="$State\ELARA_POST_REBOOT_STABLE_ENDPOINT_TRUTH_MAP.json"
$Report="$State\ELARA_STABLE_ENDPOINT_CHECK_REPORT.txt"
$Json="$State\ELARA_STABLE_ENDPOINT_CHECK_REPORT.json"

$ErrorActionPreference = 'Stop'
foreach ($color in 'GREEN','YELLOW') {
  $lockPath = Join-Path $State "ELARA_STABLE_ENDPOINT_CHECK_V2_$color.lock"
  if (Test-Path -LiteralPath $lockPath) { Remove-Item -LiteralPath $lockPath }
}

$Map=Get-Content $MapPath -Raw | ConvertFrom-Json
$Routes=@($Map.stable_routes)

if (-not $Map.stable_routes) { throw "No stable routes configured" }

function Get-PortState($Name,$Port){
  $c=Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
  if($c){
    $p=Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
    [pscustomobject]@{
      name=$Name
      port=$Port
      listening=$true
      pid=$c.OwningProcess
      process=$p.ProcessName
    }
  }else{
    [pscustomobject]@{
      name=$Name
      port=$Port
      listening=$false
      pid=$null
      process=$null
    }
  }
}

$Ports=@()
$Endpoints=@()

foreach($r in $Routes){
  $Ports += Get-PortState $r.name $r.port
  $url=("http://127.0.0.1:{0}{1}" -f $r.port,$r.endpoint)

  try{
    $resp=Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 3
    $Endpoints += [pscustomobject]@{
      name=$r.name
      port=$r.port
      endpoint=$r.endpoint
      url=$url
      ok=$true
      status_code=[int]$resp.StatusCode
      error=$null
    }
  }catch{
    $statusCode=$null
    if ($_.Exception.Response) { $statusCode=[int]$_.Exception.Response.StatusCode }
    $Endpoints += [pscustomobject]@{
      name=$r.name
      port=$r.port
      endpoint=$r.endpoint
      url=$url
      ok=$false
      status_code=$statusCode
      error=$_.Exception.Message
    }
  }
}

$GreenPorts=@($Ports | Where-Object { $_.listening })
$MissingPorts=@($Ports | Where-Object { -not $_.listening })
$GreenEndpoints=@($Endpoints | Where-Object { $_.ok })
$FailedEndpoints=@($Endpoints | Where-Object { -not $_.ok })

$Status="YELLOW"
if($MissingPorts.Count -eq 0 -and $FailedEndpoints.Count -eq 0){ $Status="GREEN" }

$Obj=[pscustomobject]@{
  system="ELARA"
  milestone="STABLE_ENDPOINT_CHECK_V2"
  generated=(Get-Date -Format o)
  status=$Status
  mode="stable_endpoint_truth_map_v2_check_no_edits"
  ports=$Ports
  endpoints=$Endpoints
  ports_green="$($GreenPorts.Count) / $($Routes.Count)"
  endpoints_green="$($GreenEndpoints.Count) / $($Routes.Count)"
  missing_ports=$MissingPorts
  failed_endpoints=$FailedEndpoints
  source_truth_map=$MapPath
}

$Obj | ConvertTo-Json -Depth 30 | Set-Content $Json -Encoding UTF8

$lines=@()
$lines+="============================================================"
$lines+=" ELARA STABLE ENDPOINT CHECK V2"
$lines+="============================================================"
$lines+="Generated: $($Obj.generated)"
$lines+="Status: $Status"
$lines+="Ports green: $($Obj.ports_green)"
$lines+="Endpoints green: $($Obj.endpoints_green)"
$lines+=""
$lines+="PORTS"
foreach($p in ($Ports | Sort-Object port)){
  $lines+=("{0,-18} port={1,-5} listening={2,-5} pid={3,-8} proc={4}" -f $p.name,$p.port,$p.listening,$p.pid,$p.process)
}
$lines+=""
$lines+="ENDPOINTS"
foreach($e in ($Endpoints | Sort-Object port)){
  $lines+=("{0,-18} port={1,-5} endpoint={2,-10} ok={3,-5} status={4}" -f $e.name,$e.port,$e.endpoint,$e.ok,$e.status_code)
  if(-not $e.ok){ $lines+="  error: $($e.error)" }
}
$lines+=""
$lines+="MISSING PORTS"
if($MissingPorts.Count -eq 0){ $lines+="none" } else { foreach($m in $MissingPorts){ $lines+="- $($m.name) port=$($m.port)" } }
$lines+=""
$lines+="FAILED ENDPOINTS"
if($FailedEndpoints.Count -eq 0){ $lines+="none" } else { foreach($f in $FailedEndpoints){ $lines+="- $($f.name) $($f.url) error=$($f.error)" } }
$lines+=""
$lines+="JSON: $Json"
$lines+="============================================================"

$lines | Set-Content $Report -Encoding UTF8
Get-Content $Report

if($Status -eq "GREEN"){
  "STABLE_ENDPOINT_CHECK_V2_GREEN $(Get-Date -Format o)" |
    Set-Content "$State\ELARA_STABLE_ENDPOINT_CHECK_V2_GREEN.lock" -Encoding UTF8
}else{
  "STABLE_ENDPOINT_CHECK_V2_YELLOW $(Get-Date -Format o)" |
    Set-Content "$State\ELARA_STABLE_ENDPOINT_CHECK_V2_YELLOW.lock" -Encoding UTF8
}
