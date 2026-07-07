$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$taskDir = Resolve-Path ".trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation"
$webDir = Join-Path $taskDir "screenshots/web"
$flutterDir = Join-Path $taskDir "screenshots/flutter"
$comparisonDir = Join-Path $taskDir "screenshots/comparisons"
New-Item -ItemType Directory -Force -Path $comparisonDir | Out-Null

$names = @(
  "home-initial",
  "calendar-initial",
  "recipes-ingredient-sheet",
  "auth-drawer"
)

foreach ($name in $names) {
  $webPath = Join-Path $webDir "$name.png"
  $flutterPath = Join-Path $flutterDir "$name.png"
  if (!(Test-Path $webPath)) {
    throw "Missing Web screenshot: $webPath"
  }
  if (!(Test-Path $flutterPath)) {
    throw "Missing Flutter screenshot: $flutterPath"
  }

  $web = [System.Drawing.Image]::FromFile($webPath)
  $flutter = [System.Drawing.Image]::FromFile($flutterPath)
  try {
    $labelHeight = 34
    $gap = 12
    $width = $web.Width + $flutter.Width + $gap
    $height = [Math]::Max($web.Height, $flutter.Height) + $labelHeight
    $canvas = New-Object System.Drawing.Bitmap $width, $height
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    try {
      $graphics.Clear([System.Drawing.Color]::White)
      $font = New-Object System.Drawing.Font "Arial", 12, ([System.Drawing.FontStyle]::Bold)
      $brush = [System.Drawing.Brushes]::Black
      $graphics.DrawString("Web baseline", $font, $brush, 8, 8)
      $graphics.DrawString("Flutter WebParity", $font, $brush, ($web.Width + $gap + 8), 8)
      $graphics.DrawImage($web, 0, $labelHeight, $web.Width, $web.Height)
      $graphics.DrawImage($flutter, ($web.Width + $gap), $labelHeight, $flutter.Width, $flutter.Height)
      $outPath = Join-Path $comparisonDir "$name-side-by-side.png"
      $canvas.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
      Write-Output "created $outPath"
    } finally {
      $graphics.Dispose()
      $canvas.Dispose()
    }
  } finally {
    $web.Dispose()
    $flutter.Dispose()
  }
}
