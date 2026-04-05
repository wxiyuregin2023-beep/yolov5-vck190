$ErrorActionPreference = 'Stop'

$projectDir = 'C:\Users\LOCC\Desktop\yolov5\fpga\project'
$repoDir = 'C:\Users\LOCC\Desktop\yolov5'
$runDir = Join-Path $projectDir 'cmdline_xsim_frame'
$vivadoBinDir = 'C:\Xilinx\Vivado\2022.2\bin'
$xvlogExe = Join-Path $vivadoBinDir 'xvlog.bat'
$xelabExe = Join-Path $vivadoBinDir 'xelab.bat'
$xsimExe = Join-Path $vivadoBinDir 'xsim.bat'
$glblSrc = 'C:/Xilinx/Vivado/2022.2/data/verilog/src/glbl.v'
$snapshot = 'tb_frame_conv6_first_layer'

if (Test-Path $runDir) {
    $resolvedRunDir = (Resolve-Path $runDir).Path
    if (-not $resolvedRunDir.StartsWith($projectDir, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to delete run directory outside workspace: $resolvedRunDir"
    }
    Remove-Item -LiteralPath $resolvedRunDir -Recurse -Force
}
New-Item -ItemType Directory -Path $runDir | Out-Null

$prjPath = Join-Path $runDir 'design.prj'
@(
    ('sv xil_defaultlib "{0}"' -f (Join-Path $repoDir 'fpga\yolo_fpga_pkg.sv')),
    ('sv xil_defaultlib "{0}"' -f (Join-Path $repoDir 'fpga\frame_stream6_window_gen.sv')),
    ('sv xil_defaultlib "{0}"' -f (Join-Path $repoDir 'fpga\conv6_mac_core.sv')),
    ('sv xil_defaultlib "{0}"' -f (Join-Path $repoDir 'fpga\frame_conv6_first_layer.sv')),
    ('sv xil_defaultlib "{0}"' -f (Join-Path $repoDir 'fpga\tb_frame_conv6_first_layer.sv')),
    ('verilog xil_defaultlib "{0}"' -f $glblSrc)
) | Set-Content -LiteralPath $prjPath

$simTclPath = Join-Path $runDir 'run_all.tcl'
@'
run all
exit
'@ | Set-Content -LiteralPath $simTclPath

Push-Location $runDir
try {
    & $xvlogExe --incr --relax -i (Join-Path $repoDir 'fpga') -i $repoDir -prj $prjPath
    if ($LASTEXITCODE -ne 0) {
        throw "xvlog failed with exit code $LASTEXITCODE"
    }

    & $xelabExe --incr --debug typical --relax --mt 2 `
        -L xil_defaultlib `
        --snapshot $snapshot `
        xil_defaultlib.tb_frame_conv6_first_layer `
        xil_defaultlib.glbl `
        -log elaborate.log
    if ($LASTEXITCODE -ne 0) {
        throw "xelab failed with exit code $LASTEXITCODE"
    }

    & $xsimExe $snapshot -tclbatch 'run_all.tcl' -log simulate.log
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

if ($combinedLog -match 'Fatal:' -or $combinedLog -match 'ERROR: timeout waiting for frame first-layer completion') {
    throw "Simulation reported a fatal runtime error. See $simLog and $kernelLog"
}

if ($combinedLog -notmatch 'INFO: frame first-layer simulation completed\.') {
    throw "Simulation did not reach the frame first-layer completion message. See $simLog and $kernelLog"
}

Write-Host "XSIM full-frame first-layer simulation completed successfully."
