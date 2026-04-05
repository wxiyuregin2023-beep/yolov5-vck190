param(
    [switch]$UseExpandedRom,
    [switch]$UseMainFullFrameFirstLayer,
    [switch]$ReuseRunDir
)

$ErrorActionPreference = 'Stop'

$projectDir = 'C:\Users\LOCC\Desktop\yolov5\fpga\project'
$repoDir = 'C:\Users\LOCC\Desktop\yolov5'
$fpgaDir = Join-Path $repoDir 'fpga'
$runDirName = if ($UseMainFullFrameFirstLayer) { 'cmdline_xsim_main_full_frame' } else { 'cmdline_xsim' }
$runDir = Join-Path $projectDir $runDirName
$fileListPath = Join-Path $projectDir 'cmdline_sim_files.txt'
$vivadoBinDir = 'C:\Xilinx\Vivado\2022.2\bin'
$xvlogExe = Join-Path $vivadoBinDir 'xvlog.bat'
$xelabExe = Join-Path $vivadoBinDir 'xelab.bat'
$xsimExe = Join-Path $vivadoBinDir 'xsim.bat'
$protoDir = Join-Path $projectDir 'project.ip_user_files\sim_scripts\xlnoc\xsim\protoinst_files'
$nocAttrsSrc = Join-Path $projectDir 'project.ip_user_files\sim_scripts\xlnoc\xsim\nocattrs.dat'
$xsimIniSrc = Join-Path $projectDir 'project.ip_user_files\sim_scripts\xlnoc\xsim\xsim.ini'
$glblSrc = 'C:/Xilinx/Vivado/2022.2/data/verilog/src/glbl.v'
$snapshot = 'tb_vck190_yolov5_cmdline'
$defineArgs = @()
$useProtocolAnalysis = $true
$xelabDebugLevel = 'typical'
$useBatchMode = $false

if ($UseMainFullFrameFirstLayer) {
    $defineArgs += '-d'
    $defineArgs += 'USE_EXPANDED_EXPORTED_LAYER_ROM'
    $defineArgs += '-d'
    $defineArgs += 'USE_MAIN_FULL_FRAME_FIRST_LAYER'
    # Keep the main full-frame path aligned with Vivado GUI settings.
    # The lighter batch/debug-off path has been observed to crash inside xsim trace handling.
    $useProtocolAnalysis = $true
    $xelabDebugLevel = 'typical'
} elseif ($UseExpandedRom) {
    $defineArgs += '-d'
    $defineArgs += 'USE_EXPANDED_EXPORTED_LAYER_ROM'
} else {
    $defineArgs += '-d'
    $defineArgs += 'USE_EXPORTED_LAYER_ROM'
}

if (-not (Test-Path $fileListPath)) {
    throw "Missing file list: $fileListPath"
}

if ((Test-Path $runDir) -and -not $ReuseRunDir) {
    $resolvedRunDir = (Resolve-Path $runDir).Path
    if (-not $resolvedRunDir.StartsWith($projectDir, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to delete run directory outside workspace: $resolvedRunDir"
    }
    Remove-Item -LiteralPath $resolvedRunDir -Recurse -Force
}

New-Item -ItemType Directory -Path $runDir -Force | Out-Null
Copy-Item -LiteralPath $nocAttrsSrc -Destination (Join-Path $runDir 'nocattrs.dat') -Force
Copy-Item -LiteralPath $xsimIniSrc -Destination (Join-Path $runDir 'xsim.ini') -Force
[System.IO.File]::AppendAllText(
    (Join-Path $runDir 'xsim.ini'),
    [Environment]::NewLine + 'xil_defaultlib=xsim.dir/xil_defaultlib' +
    [Environment]::NewLine + 'xlconstant_v1_1_7=xsim.dir/xlconstant_v1_1_7' +
    [Environment]::NewLine + 'noc_nps_v1_0_0=xsim.dir/noc_nps_v1_0_0' +
    [Environment]::NewLine
)

$protoDstDir = Join-Path $runDir 'protoinst_files'
New-Item -ItemType Directory -Path $protoDstDir -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $protoDir 'bd_b846.protoinst') -Destination $protoDstDir -Force
Copy-Item -LiteralPath (Join-Path $protoDir 'vck190_noc_ddr_bd.protoinst') -Destination $protoDstDir -Force
Copy-Item -LiteralPath (Join-Path $protoDir 'xlnoc.protoinst') -Destination $protoDstDir -Force

$headers = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::OrdinalIgnoreCase)
$prjLines = New-Object System.Collections.Generic.List[string]

foreach ($line in Get-Content $fileListPath) {
    if ([string]::IsNullOrWhiteSpace($line)) {
        continue
    }

    $parts = $line.Split('|')
    if ($parts.Count -lt 3) {
        throw "Unexpected file list entry: $line"
    }

    $path = $parts[0]
    $fileType = $parts[1]
    $lib = $parts[2]

    if ($fileType -match 'Header') {
        $null = $headers.Add((Split-Path -Parent $path))
        continue
    }

    switch ($fileType) {
        'SystemVerilog' { $lang = 'sv' }
        'Verilog' { $lang = 'verilog' }
        default { continue }
    }

    $prjLines.Add(('{0} {1} "{2}"' -f $lang, $lib, $path))
}

$prjLines.Add(('verilog xil_defaultlib "{0}"' -f $glblSrc))

$prjPath = Join-Path $runDir 'design.prj'
$prjLines | Set-Content -LiteralPath $prjPath

$simTclPath = Join-Path $runDir 'run_all.tcl'
@'
run all
exit
'@ | Set-Content -LiteralPath $simTclPath

$includeArgs = @()
$includeArgs += '-i'
$includeArgs += $fpgaDir
$includeArgs += '-i'
$includeArgs += $repoDir
foreach ($dir in $headers) {
    $includeArgs += '-i'
    $includeArgs += $dir
}

Push-Location $runDir
try {
    $simTclRel = 'run_all.tcl'

    & $xvlogExe --incr --relax @defineArgs @includeArgs -prj $prjPath
    if ($LASTEXITCODE -ne 0) {
        throw "xvlog failed with exit code $LASTEXITCODE"
    }

    & $xelabExe --incr --debug $xelabDebugLevel --relax --mt auto `
        -L xil_defaultlib `
        -L xlconstant_v1_1_7 `
        -L uvm `
        -L unisims_ver `
        -L unimacro_ver `
        -L secureip `
        -L xpm `
        -L noc_nps_v1_0_0 `
        --snapshot $snapshot `
        xil_defaultlib.tb_vck190_yolov5 `
        xil_defaultlib.glbl `
        -log elaborate.log
    if ($LASTEXITCODE -ne 0) {
        throw "xelab failed with exit code $LASTEXITCODE"
    }

    $xsimArgs = @(
        $snapshot,
        '-tclbatch', $simTclRel,
        '-onfinish', 'quit',
        '-log', 'simulate.log'
    )
    if ($useBatchMode) {
        $xsimArgs += @('-simmode', 'batch')
    }
    if ($useProtocolAnalysis) {
        $xsimArgs += @(
            '-protoinst', 'protoinst_files/bd_b846.protoinst',
            '-protoinst', 'protoinst_files/vck190_noc_ddr_bd.protoinst',
            '-protoinst', 'protoinst_files/xlnoc.protoinst'
        )
    }

    & $xsimExe @xsimArgs
    if ($LASTEXITCODE -ne 0) {
        throw "xsim failed with exit code $LASTEXITCODE"
    }
}
finally {
    Pop-Location
}

$kernelLog = Join-Path $runDir ("xsim.dir\{0}\xsimkernel.log" -f $snapshot)
$simLog = Join-Path $runDir 'simulate.log'
$combinedLog = ''
if (Test-Path $simLog) {
    $combinedLog += [System.IO.File]::ReadAllText($simLog)
}
if (Test-Path $kernelLog) {
    $combinedLog += [Environment]::NewLine
    $combinedLog += [System.IO.File]::ReadAllText($kernelLog)
}

if ($combinedLog -match 'Fatal:' -or $combinedLog -match 'ERROR: timeout waiting for done') {
    throw "Simulation reported a fatal runtime error. See $simLog and $kernelLog"
}

if (($combinedLog -notmatch 'INFO: simulation completed\.') -and
    ($combinedLog -notmatch 'INFO: first-layer simulation completed\.')) {
    throw "Simulation did not reach the testbench completion message. See $simLog and $kernelLog"
}

if ($UseMainFullFrameFirstLayer) {
    Write-Host "XSIM behavioral simulation completed successfully with top-level main full-frame first-layer mode."
} elseif ($UseExpandedRom) {
    Write-Host "XSIM behavioral simulation completed successfully with expanded exported ROM."
} else {
    Write-Host "XSIM behavioral simulation completed successfully."
}
