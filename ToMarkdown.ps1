param(
  [Parameter(Mandatory=$true)]
  [string]$InputDir,

  [Parameter(Mandatory=$true)]
  [string]$OutputDir,

  # Comma-separated: ".pdf,.docx,.xlsx,.pptx,.txt,.html"
  [string]$Extensions = ".pdf,.docx,.doc,.xlsx,.xls,.pptx,.ppt,.csv,.txt,.md,.html,.htm,.json,.xml",

  [switch]$Recurse,

  # If set, call: python -m markitdown --use-plugins
  [switch]$UsePlugins,

  # Azure Document Intelligence (optional)
  [string]$DocumentIntelligenceEndpoint = "",

  # If set, OCR PDFs first with OCRmyPDF, then run MarkItDown
  [switch]$OcrPdf,

  # OCR language for OCRmyPDF (only used if -OcrPdf)
  [string]$OcrLang = "eng",

  # OCR mode: "skip-text" (recommended) or "force-ocr"
  [ValidateSet("skip-text","force-ocr")]
  [string]$OcrMode = "skip-text",

  # Additional args (string) to pass through to markitdown (optional)
  [string]$ExtraArgs = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Ensure-Dir([string]$p) {
  if (!(Test-Path -LiteralPath $p)) {
    New-Item -ItemType Directory -Force -Path $p | Out-Null
  }
}

function Is-TempPath([string]$p) {
  $tp = [IO.Path]::GetTempPath()
  return $p.StartsWith($tp, [System.StringComparison]::OrdinalIgnoreCase)
}

# Resolve paths
$InputDir = (Resolve-Path -LiteralPath $InputDir).Path
Ensure-Dir $OutputDir
$OutputDir = (Resolve-Path -LiteralPath $OutputDir).Path

# Build extension set
$extSet = @{}
$Extensions.Split(",") | ForEach-Object {
  $e = $_.Trim().ToLower()
  if ($e -and !$e.StartsWith(".")) { $e = "." + $e }
  if ($e) { $extSet[$e] = $true }
}

# List files
$items = if ($Recurse) {
  Get-ChildItem -LiteralPath $InputDir -Recurse -File
} else {
  Get-ChildItem -LiteralPath $InputDir -File
}

# Filter by extensions
$items = $items | Where-Object { $extSet.ContainsKey($_.Extension.ToLower()) }

function Build-MarkItDownArgs([string]$srcPath, [string]$dstPath) {
  # Always invoke as module to avoid PATH issues with console script on Windows Store Python
  $args = @("-m", "markitdown", $srcPath, "-o", $dstPath)

  if ($UsePlugins) {
    $args = @("-m", "markitdown", "--use-plugins", $srcPath, "-o", $dstPath)
  }

  if ($DocumentIntelligenceEndpoint) {
    # markitdown CLI: -d -e "<endpoint>"
    $args += @("-d", "-e", $DocumentIntelligenceEndpoint)
  }

  if ($ExtraArgs) {
    # Basic passthrough; for complex quoting prefer adding structured params
    $args += $ExtraArgs
  }

  return ,$args
}

# Optional preflight: if OCR requested, check Ghostscript installed (gswin64c)
if ($OcrPdf) {
  $gs = (Get-Command gswin64c -ErrorAction SilentlyContinue)
  if (-not $gs) {
    Write-Warning "Ghostscript (gswin64c) not found. OCR will be skipped. Install Ghostscript to enable OCRmyPDF."
    $OcrPdf = $false
  }
}

$ok = 0
$fail = 0

foreach ($f in $items) {
  $tempPdf = $null
  try {
    $rel = $f.FullName.Substring($InputDir.Length).TrimStart('\')
    $dst = Join-Path $OutputDir ([IO.Path]::ChangeExtension($rel, ".md"))
    Ensure-Dir (Split-Path -Parent $dst)

    $srcToConvert = $f.FullName

    # Optional: OCR PDFs first (creates searchable PDF), then convert that
    if ($OcrPdf -and $f.Extension.ToLower() -eq ".pdf") {
      $tempPdf = [IO.Path]::Combine(
        [IO.Path]::GetTempPath(),
        ("ocr_" + [IO.Path]::GetFileNameWithoutExtension($f.Name) + "_" + [Guid]::NewGuid().ToString("N") + ".pdf")
      )

      $ocrFlag = if ($OcrMode -eq "force-ocr") { "--force-ocr" } else { "--skip-text" }

      try {
        & python -m ocrmypdf -l $OcrLang $ocrFlag $f.FullName $tempPdf | Out-Null

        if (Test-Path -LiteralPath $tempPdf) {
          $srcToConvert = $tempPdf
        } else {
          Write-Warning ("OCR output not created, using original PDF: " + $f.FullName)
          $srcToConvert = $f.FullName
          $tempPdf = $null
        }
      } catch {
        Write-Warning ("OCR failed, using original PDF: " + $f.FullName + " -> " + $_.Exception.Message)
        $srcToConvert = $f.FullName
        if (Test-Path -LiteralPath $tempPdf) { Remove-Item -LiteralPath $tempPdf -Force -ErrorAction SilentlyContinue }
        $tempPdf = $null
      }
    }

    $pyArgs = Build-MarkItDownArgs $srcToConvert $dst
    & python @pyArgs | Out-Null

    Write-Host ("OK   " + $f.FullName)
    $ok++
  }
  catch {
    Write-Warning ("FAIL " + $f.FullName + " -> " + $_.Exception.Message)
    $fail++
  }
  finally {
    if ($tempPdf -and (Test-Path -LiteralPath $tempPdf) -and (Is-TempPath $tempPdf)) {
      Remove-Item -LiteralPath $tempPdf -Force -ErrorAction SilentlyContinue
    }
  }
}

Write-Host ""
Write-Host ("Done. OK={0} FAIL={1} Output={2}" -f $ok, $fail, $OutputDir)
