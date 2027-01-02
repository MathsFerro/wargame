# Gera os icones (512x512) dos Game Passes, no estilo dos icones dos Developer Products, na pasta
# deste script. Uso:
#   powershell -ExecutionPolicy Bypass -File assets/images/passes/generate_passes.ps1
#
# Os passes de item usam a arte do modelo 3D do item, em art/<Item>.png, gerada por
# "node tools/models/build.js icons" (ver docs/refs/3d/modelos-low-poly.md): rode-o antes, se um
# modelo mudou. Os demais desenhos sao listas de pecas em coordenadas livres, encaixadas na tela:
#   "r cor x y largura altura" | "c cor x y raio" | "p cor x1 y1 x2 y2 ..."

Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class PassArt
{
	// Maior escala em que todos os pixels opacos da imagem, com o centro dela a (offsetX, offsetY)
	// do centro de um circulo, ficam dentro dele
	public static double MaxScale(Bitmap bitmap, double offsetX, double offsetY, double radius)
	{
		Rectangle area = new Rectangle(0, 0, bitmap.Width, bitmap.Height);
		BitmapData data = bitmap.LockBits(area, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
		byte[] bytes = new byte[data.Stride * bitmap.Height];
		Marshal.Copy(data.Scan0, bytes, 0, bytes.Length);
		bitmap.UnlockBits(data);

		double free = radius * radius - offsetX * offsetX - offsetY * offsetY;
		double best = double.MaxValue;
		for (int y = 0; y < bitmap.Height; y++)
		{
			for (int x = 0; x < bitmap.Width; x++)
			{
				if (bytes[y * data.Stride + x * 4 + 3] < 16) continue;
				double dx = x + 0.5 - bitmap.Width / 2.0;
				double dy = y + 0.5 - bitmap.Height / 2.0;
				double squared = dx * dx + dy * dy;
				if (squared < 1) continue;
				double dot = dx * offsetX + dy * offsetY;
				best = Math.Min(best, (-dot + Math.Sqrt(dot * dot + squared * free)) / squared);
			}
		}
		return best;
	}
}
"@

$ErrorActionPreference = "Stop"

function New-Color($r, $g, $b) { [System.Drawing.Color]::FromArgb(255, $r, $g, $b) }

$palette = @{
	metal = New-Color 214 220 230
	steel = New-Color 140 150 168
	dark = New-Color 72 78 94
	wood = New-Color 196 132 72
	tan = New-Color 190 170 120
	green = New-Color 70 214 110
	olive = New-Color 128 146 88
	white = New-Color 240 246 255
	yellow = New-Color 255 198 36
	red = New-Color 232 72 72
	blue = New-Color 76 150 240
	dirt = New-Color 178 128 84
	soil = New-Color 120 82 52
}
$outline = New-Color 26 29 42

# Fundo: cor do centro e da borda
$backgrounds = @{
	primary = @((New-Color 120 145 210), (New-Color 44 57 102))
	secondary = @((New-Color 92 188 196), (New-Color 24 82 100))
	gadget = @((New-Color 236 152 92), (New-Color 124 62 36))
	vip = @((New-Color 232 184 60), (New-Color 112 74 8))
	starter = @((New-Color 166 124 224), (New-Color 72 46 112))
	dirt = @((New-Color 128 214 96), (New-Color 30 106 52))
}

function New-PartPath([string]$part) {
	$values = $part.Split(" ")
	$numbers = [single[]]$values[2..($values.Length - 1)]
	$path = New-Object System.Drawing.Drawing2D.GraphicsPath
	switch ($values[0]) {
		"r" { $path.AddRectangle((New-Object System.Drawing.RectangleF($numbers[0], $numbers[1], $numbers[2], $numbers[3]))) }
		"c" { $path.AddEllipse(($numbers[0] - $numbers[2]), ($numbers[1] - $numbers[2]), (2 * $numbers[2]), (2 * $numbers[2])) }
		"p" {
			$points = for ($i = 0; $i -lt $numbers.Length; $i += 2) {
				New-Object System.Drawing.PointF($numbers[$i], $numbers[$i + 1])
			}
			$path.AddPolygon([System.Drawing.PointF[]]$points)
		}
	}
	return @{ Path = $path; Color = $palette[$values[1]] }
}

# Gira, encaixa em $maxWidth x $maxHeight e centraliza em ($centerX, $centerY). O contorno e
# desenhado antes de todos os preenchimentos, para a silhueta ficar com uma borda so
function Add-Art($graphics, $parts, $angle, $maxWidth, $maxHeight, $centerY, $centerX = 256) {
	$shapes = @($parts | ForEach-Object { New-PartPath $_ })
	$rotation = New-Object System.Drawing.Drawing2D.Matrix
	$rotation.Rotate($angle)
	$all = New-Object System.Drawing.Drawing2D.GraphicsPath
	foreach ($shape in $shapes) {
		$shape.Path.Transform($rotation)
		$all.AddPath($shape.Path, $false)
	}
	$bounds = $all.GetBounds()
	$scale = [Math]::Min($maxWidth / $bounds.Width, $maxHeight / $bounds.Height)
	$fit = New-Object System.Drawing.Drawing2D.Matrix
	$fit.Translate($centerX, $centerY)
	$fit.Scale($scale, $scale)
	$fit.Translate( - ($bounds.X + $bounds.Width / 2), - ($bounds.Y + $bounds.Height / 2))

	$thick = New-Object System.Drawing.Pen($outline, 30)
	$thick.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
	$thin = New-Object System.Drawing.Pen($outline, 7)
	$thin.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
	foreach ($shape in $shapes) {
		$shape.Path.Transform($fit)
		$graphics.DrawPath($thick, $shape.Path)
	}
	foreach ($shape in $shapes) {
		$brush = New-Object System.Drawing.SolidBrush($shape.Color)
		$graphics.FillPath($brush, $shape.Path)
		$graphics.DrawPath($thin, $shape.Path)
		$brush.Dispose()
		$shape.Path.Dispose()
	}
	$thick.Dispose()
	$thin.Dispose()
	$all.Dispose()
}

# Texto branco contornado, reduzido ate caber na largura que o recorte circular deixa livre
function Add-Label($graphics, $text, $size, $centerY) {
	$family = New-Object System.Drawing.FontFamily("Arial Black")
	$format = [System.Drawing.StringFormat]::GenericTypographic
	do {
		$path = New-Object System.Drawing.Drawing2D.GraphicsPath
		$path.AddString($text, $family, 0, $size, (New-Object System.Drawing.PointF(0, 0)), $format)
		$bounds = $path.GetBounds()
		$size -= 4
	} while ($bounds.Width -gt 300)
	$move = New-Object System.Drawing.Drawing2D.Matrix
	$move.Translate(256 - $bounds.X - $bounds.Width / 2, $centerY - $bounds.Y - $bounds.Height / 2)
	$path.Transform($move)
	$pen = New-Object System.Drawing.Pen($outline, 26)
	$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
	$graphics.DrawPath($pen, $path)
	$graphics.FillPath([System.Drawing.Brushes]::White, $path)
	$pen.Dispose()
	$path.Dispose()
	$family.Dispose()
}

# O Roblox recorta o icone do passe em circulo: a arte precisa caber nele, com folga
$circle = @{ Center = 256; Radius = 238 }
# Onde a arte do modelo fica: centro, tamanho maximo e quanto ela pode crescer alem do arquivo
$modelArt = @{ CenterX = 256; CenterY = 196; MaxWidth = 460; MaxHeight = 310; MaxScale = 1.15 }

function New-Canvas($background) {
	$colors = $backgrounds[$background]
	$bitmap = New-Object System.Drawing.Bitmap(512, 512)
	$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
	$graphics.Clear($colors[1])
	$glow = New-Object System.Drawing.Drawing2D.GraphicsPath
	$glow.AddEllipse(-20, -20, 552, 552)
	$gradient = New-Object System.Drawing.Drawing2D.PathGradientBrush($glow)
	$gradient.CenterColor = $colors[0]
	$gradient.SurroundColors = [System.Drawing.Color[]]@($colors[1])
	$graphics.FillPath($gradient, $glow)
	$gradient.Dispose()
	$glow.Dispose()

	return @{ Bitmap = $bitmap; Graphics = $graphics }
}

function Save-Icon($canvas, $name) {
	$canvas.Bitmap.Save((Join-Path $PSScriptRoot "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
	$canvas.Graphics.Dispose()
	$canvas.Bitmap.Dispose()
}

# A arte do modelo (art/<Item>.png), do maior tamanho que cabe no lugar dela e no recorte circular
function Add-ModelArt($graphics, $item) {
	$file = Join-Path $PSScriptRoot "art/$item.png"
	if (-not (Test-Path $file)) { throw "arte nao encontrada: $file (rode node tools/models/build.js icons)" }
	$art = New-Object System.Drawing.Bitmap($file)
	$inCircle = [PassArt]::MaxScale(
		$art, ($modelArt.CenterX - $circle.Center), ($modelArt.CenterY - $circle.Center), $circle.Radius)
	$scale = [Math]::Min(
		[Math]::Min($inCircle, $modelArt.MaxScale),
		[Math]::Min($modelArt.MaxWidth / $art.Width, $modelArt.MaxHeight / $art.Height))
	$width = $art.Width * $scale
	$height = $art.Height * $scale
	$graphics.DrawImage($art, [single]($modelArt.CenterX - $width / 2), [single]($modelArt.CenterY - $height / 2),
		[single]$width, [single]$height)
	$art.Dispose()
}

function Add-Extra($graphics, $extra) {
	Add-Art $graphics $extra.Parts 0 $extra.Width $extra.Height $extra.CenterY $extra.CenterX
}

function New-Icon($name, $background, $label, $angle, $parts) {
	$canvas = New-Canvas $background
	Add-Art $canvas.Graphics $parts $angle 390 270 205
	Add-Label $canvas.Graphics $label 84 395
	Save-Icon $canvas $name
}

# Passe de um item: a arte do modelo dele. $extra sao pecas desenhadas junto da arte, atras dela
# ou, com InFront, na frente: @{ Parts; Width; Height; CenterX; CenterY; InFront }
function New-ModelIcon($name, $background, $label, $item, $extra = $null) {
	$canvas = New-Canvas $background
	if ($extra -and -not $extra.InFront) { Add-Extra $canvas.Graphics $extra }
	Add-ModelArt $canvas.Graphics $item
	if ($extra -and $extra.InFront) { Add-Extra $canvas.Graphics $extra }
	Add-Label $canvas.Graphics $label 84 395
	Save-Icon $canvas $name
}

# --- Primarias ---
New-ModelIcon "m4a1" "primary" "M4A1" "Rifle"
New-ModelIcon "kar98k" "primary" "KAR98K" "Kar98k"
New-ModelIcon "m870" "primary" "M870" "M870"
New-ModelIcon "p90" "primary" "P90" "P90"
New-ModelIcon "ak47" "primary" "AK47" "AK47"
New-ModelIcon "famas" "primary" "FAMAS" "FAMAS"
New-ModelIcon "m249" "primary" "M249" "M249"
New-ModelIcon "awm" "primary" "AWM" "AWM"
New-ModelIcon "aa12" "primary" "AA-12" "AA12"
New-ModelIcon "vss" "primary" "VSS" "VSS"
New-ModelIcon "minigun" "primary" "MINIGUN" "Minigun"

# --- Secundarias ---
New-ModelIcon "glock-18" "secondary" "GLOCK 18" "Glock18"
New-ModelIcon "m1911" "secondary" "M1911" "M1911"
New-ModelIcon "mauser-c96" "secondary" "MAUSER" "MauserC96"
New-ModelIcon "mk23" "secondary" "MK23" "MK23"
New-ModelIcon "revolver" "secondary" "REVOLVER" "Revolver"
New-ModelIcon "sawed-off" "secondary" "SAWED-OFF" "SawedOff"
New-ModelIcon "desert-eagle" "secondary" "DEAGLE" "DesertEagle"

# --- Gadgets ---
New-ModelIcon "binoculars" "gadget" "BINOCS" "Binoculars"
New-ModelIcon "med-kit" "gadget" "MED KIT" "MedKit"
New-ModelIcon "smoke-grenade" "gadget" "SMOKE" "Smoke"
New-ModelIcon "shield-box" "gadget" "SHIELD BOX" "ShieldBox"

# --- Vantagens ---
New-Icon "vip" "vip" "VIP" 0 @(
	"p yellow 30 60 120 130 200 20 280 130 370 60 340 250 60 250", "r yellow 60 250 280 44", "c white 30 55 24", "c white 200 22 26",
	"c white 370 55 24", "c red 200 190 30", "c blue 118 200 20", "c green 282 200 20"
)
# A Vector do pacote, com o presente na frente dela
New-ModelIcon "starter-pack" "starter" "STARTER" "Vector" @{
	Parts = @(
		"r yellow 0 40 170 130", "r red 72 40 28 130", "r yellow -8 30 186 30", "r red 72 30 28 30",
		"p red 86 30 42 -10 78 -10", "p red 86 30 130 -10 94 -10"
	)
	Width = 124; Height = 124; CenterX = 396; CenterY = 262; InFront = $true
}

function Get-Cube($x, $y, $size) {
	"r dirt $x $y $size $size"
	"r green $x $y $size $([int]($size * 0.26))"
	"r soil $($x + [int]($size * 0.22)) $($y + [int]($size * 0.5)) $([int]($size * 0.18)) $([int]($size * 0.18))"
	"r soil $($x + [int]($size * 0.62)) $($y + [int]($size * 0.7)) $([int]($size * 0.16)) $([int]($size * 0.16))"
}

New-Icon "more-dirt-1" "dirt" "100 DIRT" 0 @(Get-Cube 100 100 200)
New-Icon "more-dirt-2" "dirt" "150 DIRT" 0 @((Get-Cube 20 150 160) + (Get-Cube 210 150 160))
New-Icon "more-dirt-3" "dirt" "200 DIRT" 0 @((Get-Cube 20 170 150) + (Get-Cube 190 170 150) + (Get-Cube 105 10 150))
# A pa do jogo, com os cubos de terra atras dela
New-ModelIcon "2x-dirt" "dirt" "2x DIRT" "Shovel" @{
	Parts = @((Get-Cube 0 90 130) + (Get-Cube 100 0 90))
	Width = 190; Height = 190; CenterX = 372; CenterY = 236
}
