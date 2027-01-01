# Gera os icones dos produtos de 2x XP (512x512), no estilo dos de Self-revive, na pasta deste
# script. Uso:
#   powershell -ExecutionPolicy Bypass -File assets/images/products/generate_boost.ps1

Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

function New-Color($r, $g, $b) { [System.Drawing.Color]::FromArgb(255, $r, $g, $b) }

$outline = New-Color 26 29 42
$yellow = New-Color 255 198 36
$white = New-Color 240 246 255
$outlineWidth = 34 # metade fica por baixo do preenchimento

function Add-Shape($graphics, $path, $color) {
	$pen = New-Object System.Drawing.Pen($outline, $outlineWidth)
	$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
	$brush = New-Object System.Drawing.SolidBrush($color)
	$graphics.DrawPath($pen, $path)
	$graphics.FillPath($brush, $path)
	$pen.Dispose()
	$brush.Dispose()
	$path.Dispose()
}

# Cabeca e ombros, centrados em $x, com o topo da cabeca em $top
function Add-Person($graphics, $x, $top, $scale, $color) {
	$head = New-Object System.Drawing.Drawing2D.GraphicsPath
	$head.AddEllipse([single]($x - 58 * $scale), [single]$top, [single](116 * $scale), [single](116 * $scale))
	Add-Shape $graphics $head $color

	$body = New-Object System.Drawing.Drawing2D.GraphicsPath
	$left = [single]($x - 98 * $scale)
	$width = [single](196 * $scale)
	$shoulder = [single]($top + 134 * $scale)
	$bottom = [single]($top + 250 * $scale)
	$radius = [single](150 * $scale)
	$body.AddArc($left, $shoulder, $radius, $radius, 180, 90)
	$body.AddArc([single]($left + $width - $radius), $shoulder, $radius, $radius, 270, 90)
	$body.AddLine([single]($left + $width), $bottom, $left, $bottom)
	$body.CloseFigure()
	Add-Shape $graphics $body $color
}

function Add-Label($graphics, $text) {
	$path = New-Object System.Drawing.Drawing2D.GraphicsPath
	$family = New-Object System.Drawing.FontFamily("Arial Black")
	$format = New-Object System.Drawing.StringFormat
	$format.Alignment = [System.Drawing.StringAlignment]::Center
	$origin = New-Object System.Drawing.PointF(256, 326)
	$path.AddString($text, $family, 0, 96, $origin, $format)
	Add-Shape $graphics $path (New-Color 255 255 255)
	$format.Dispose()
	$family.Dispose()
}

function New-Icon($fileName, $centerColor, $edgeColor, [scriptblock]$drawPeople) {
	$bitmap = New-Object System.Drawing.Bitmap(512, 512)
	$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$graphics.Clear($edgeColor)

	$circle = New-Object System.Drawing.Drawing2D.GraphicsPath
	$circle.AddEllipse(-20, -20, 552, 552)
	$gradient = New-Object System.Drawing.Drawing2D.PathGradientBrush($circle)
	$gradient.CenterColor = $centerColor
	$gradient.SurroundColors = [System.Drawing.Color[]]@($edgeColor)
	$graphics.FillPath($gradient, $circle)
	$gradient.Dispose()
	$circle.Dispose()

	& $drawPeople $graphics
	Add-Label $graphics "2x XP"

	$bitmap.Save((Join-Path $PSScriptRoot $fileName), [System.Drawing.Imaging.ImageFormat]::Png)
	$graphics.Dispose()
	$bitmap.Dispose()
}

# Roxo: so o comprador. Verde: o time inteiro (cores dos cards da loja)
New-Icon "my-2x-xp.png" (New-Color 166 124 224) (New-Color 72 46 112) {
	param($graphics)
	Add-Person $graphics 256 48 1.08 $yellow
}

New-Icon "team-2x-xp.png" (New-Color 128 214 96) (New-Color 30 106 52) {
	param($graphics)
	Add-Person $graphics 124 82 0.82 $white
	Add-Person $graphics 388 82 0.82 $white
	Add-Person $graphics 256 58 1.04 $yellow
}
