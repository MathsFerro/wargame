# Gera os icones (512x512) dos Game Passes, no estilo dos icones dos Developer Products, na pasta
# deste script. Uso:
#   powershell -ExecutionPolicy Bypass -File assets/images/passes/generate_passes.ps1
#
# Cada desenho e uma lista de pecas em coordenadas livres (arma vista de lado, cano para a direita),
# encaixada e centralizada na tela:
#   "r cor x y largura altura" | "c cor x y raio" | "p cor x1 y1 x2 y2 ..."

Add-Type -AssemblyName System.Drawing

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

# Gira, encaixa em $maxWidth x $maxHeight e centraliza em (256, $centerY). O contorno e desenhado
# antes de todos os preenchimentos, para a silhueta ficar com uma borda so
function Add-Art($graphics, $parts, $angle, $maxWidth, $maxHeight, $centerY) {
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
	$fit.Translate(256, $centerY)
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

function New-Icon($name, $background, $label, $angle, $parts) {
	$colors = $backgrounds[$background]
	$bitmap = New-Object System.Drawing.Bitmap(512, 512)
	$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$graphics.Clear($colors[1])
	$circle = New-Object System.Drawing.Drawing2D.GraphicsPath
	$circle.AddEllipse(-20, -20, 552, 552)
	$gradient = New-Object System.Drawing.Drawing2D.PathGradientBrush($circle)
	$gradient.CenterColor = $colors[0]
	$gradient.SurroundColors = [System.Drawing.Color[]]@($colors[1])
	$graphics.FillPath($gradient, $circle)
	$gradient.Dispose()
	$circle.Dispose()

	Add-Art $graphics $parts $angle 390 270 205
	Add-Label $graphics $label 84 395

	$bitmap.Save((Join-Path $PSScriptRoot "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
	$graphics.Dispose()
	$bitmap.Dispose()
}

# --- Primarias ---
New-Icon "m4a1" "primary" "M4A1" -22 @(
	"p dark 0 60 80 52 80 92 0 122", "r steel 80 52 130 40", "r dark 210 56 90 32", "r metal 300 64 90 12",
	"r metal 374 56 16 28", "r dark 110 32 70 14", "r dark 118 44 12 10", "r dark 162 44 12 10", "p dark 282 56 300 56 292 30",
	"p dark 98 92 130 92 112 150 82 142", "p steel 158 92 194 92 210 164 176 168"
)
New-Icon "kar98k" "primary" "KAR98K" -22 @(
	"p wood 0 78 90 58 300 58 300 86 140 90 100 98 70 100 0 130", "r steel 150 46 90 14", "r metal 300 62 110 12",
	"r dark 392 48 8 16", "p metal 196 52 212 52 226 96 212 100", "c metal 220 100 11", "r dark 262 56 12 32"
)
New-Icon "m870" "primary" "M870" -22 @(
	"p wood 0 72 100 54 120 58 120 92 80 98 0 132", "r steel 112 52 110 42", "r metal 222 54 170 16", "r dark 222 74 150 14",
	"r wood 250 68 80 30", "p dark 130 94 156 94 148 112 128 108"
)
New-Icon "p90" "primary" "P90" -20 @(
	"p dark 30 60 300 60 300 96 262 100 250 150 220 150 206 108 180 112 172 160 40 160 30 120",
	"r tan 70 42 210 24", "r steel 300 66 50 16", "p steel 190 42 214 10 250 10 250 42", "c metal 126 120 16"
)
New-Icon "ak47" "primary" "AK47" -22 @(
	"p wood 0 74 92 56 92 92 10 128", "r steel 92 52 130 40", "r wood 222 56 80 32", "r dark 302 64 80 12", "r dark 352 40 12 28",
	"r wood 226 44 66 12", "p wood 106 92 136 92 122 146 94 138", "p dark 160 92 196 92 214 132 244 158 216 176 180 146"
)
New-Icon "famas" "primary" "FAMAS" -22 @(
	"p steel 0 66 250 66 250 110 150 110 0 140", "p dark 90 66 118 22 270 22 296 66 268 66 252 40 136 40 118 66",
	"r dark 250 70 70 30", "r metal 320 76 80 12", "r dark 60 110 40 54", "p dark 150 110 182 110 172 160 146 154", "r steel 170 110 60 14"
)
New-Icon "m249" "primary" "M249" -20 @(
	"p dark 0 56 78 60 78 100 0 124", "r steel 78 50 160 54", "r dark 120 28 90 22", "r metal 238 58 150 18", "r dark 238 76 80 18",
	"r olive 130 104 78 62", "p dark 90 104 118 104 104 154 78 148", "p metal 320 76 334 76 300 152 286 152",
	"p metal 338 76 352 76 378 152 364 152"
)
New-Icon "awm" "primary" "AWM" -22 @(
	"p olive 0 66 90 60 260 62 260 96 150 98 128 142 98 134 104 104 70 108 0 136", "r metal 260 68 150 14", "r dark 392 62 24 26",
	"r dark 110 26 150 20", "r dark 92 20 30 32", "r dark 250 20 34 32", "r steel 140 44 14 20", "r steel 210 44 14 20", "r dark 176 96 34 30"
)
New-Icon "aa12" "primary" "AA-12" -20 @(
	"p dark 0 56 70 52 70 116 0 128", "r steel 70 48 190 60", "r dark 260 56 70 44", "r metal 330 68 50 20", "r dark 110 24 110 12",
	"r dark 112 30 14 20", "r dark 204 30 14 20", "p dark 96 108 124 108 112 156 86 150", "p olive 158 108 220 108 232 170 172 176"
)
New-Icon "vss" "primary" "VSS" -22 @(
	"p wood 0 60 110 62 110 76 40 82 40 104 110 90 128 94 0 140", "r steel 108 58 100 38", "r dark 208 56 190 42",
	"r dark 118 22 100 22", "r steel 140 40 14 20", "r steel 190 40 14 20", "p dark 112 96 140 96 128 142 104 136",
	"p dark 164 96 196 96 210 150 180 154"
)
New-Icon "minigun" "primary" "MINIGUN" -18 @(
	"r metal 180 46 210 18", "r steel 180 70 220 18", "r metal 180 94 210 18", "r dark 240 38 22 82", "r dark 340 38 22 82",
	"r dark 70 34 110 92", "p dark 20 40 70 40 70 60 40 60 40 110 20 110", "r olive 90 126 90 52", "r dark 104 14 70 20"
)

# --- Secundarias ---
New-Icon "glock-18" "secondary" "GLOCK 18" -18 @(
	"r steel 40 40 250 56", "p dark 70 96 250 96 250 120 180 120 165 126 150 126 128 206 58 196", "p steel 62 196 130 204 120 264 52 256",
	"r dark 262 28 18 14", "r dark 48 28 20 14"
)
New-Icon "m1911" "secondary" "M1911" -18 @(
	"r metal 40 44 260 46", "r steel 70 90 190 22", "p steel 76 112 160 112 136 210 52 202", "p wood 88 124 142 126 124 192 72 188",
	"p dark 40 46 22 30 40 70", "r dark 280 30 12 16", "p dark 160 112 220 112 210 142 166 140"
)
New-Icon "mauser-c96" "secondary" "MAUSER" -18 @(
	"r steel 70 52 160 48", "r metal 230 62 170 16", "r dark 384 46 10 18", "r dark 160 100 64 74", "p wood 70 100 128 100 110 130 100 196 60 204 30 188 66 130",
	"p dark 78 52 60 30 90 44", "r dark 180 38 30 16"
)
New-Icon "mk23" "secondary" "MK23" -18 @(
	"r dark 20 46 220 56", "r steel 240 50 160 46", "p olive 44 102 210 102 210 126 150 126 134 206 44 198", "r steel 210 30 12 18",
	"r steel 30 30 16 18", "r metal 274 50 10 46", "r metal 366 50 10 46"
)
New-Icon "revolver" "secondary" "REVOLVER" -18 @(
	"r metal 180 50 200 30", "r steel 180 80 180 14", "r steel 100 44 90 66", "r dark 112 54 66 14", "r dark 112 82 66 14",
	"p wood 100 104 150 110 128 150 118 206 58 212 56 170", "p dark 100 46 70 30 112 30", "r dark 364 36 12 16"
)
New-Icon "sawed-off" "secondary" "SAWED-OFF" -18 @(
	"r metal 170 44 200 28", "r steel 170 72 200 28", "r dark 120 44 60 60", "r wood 190 100 110 24",
	"p wood 120 50 130 104 90 120 66 190 14 180 50 96", "p dark 136 104 172 104 162 132 134 128"
)
New-Icon "desert-eagle" "secondary" "DEAGLE" -18 @(
	"p metal 30 40 340 40 372 62 372 100 30 100", "r steel 60 100 220 26", "p dark 70 126 164 126 146 228 50 218",
	"r dark 320 22 14 20", "r dark 44 24 22 18", "p steel 164 126 232 126 218 160 170 156", "r steel 230 52 100 10"
)

# --- Gadgets ---
New-Icon "binoculars" "gadget" "BINOCS" -12 @(
	"p dark 40 40 130 40 150 200 20 200", "p dark 210 40 300 40 320 200 190 200", "r steel 130 70 80 50", "r steel 55 10 60 34",
	"r steel 225 10 60 34", "c blue 85 196 58", "c blue 255 196 58", "c white 68 178 16", "c white 238 178 16"
)
New-Icon "med-kit" "gadget" "MED KIT" 0 @(
	"p dark 130 60 130 20 270 20 270 60 244 60 244 44 156 44 156 60", "r white 40 60 320 220", "r green 172 96 56 148", "r green 126 142 148 56"
)
New-Icon "smoke-grenade" "gadget" "SMOKE" 0 @(
	"c white 300 60 58", "c white 360 90 46", "c white 260 110 44", "c metal 330 130 40", "r olive 90 110 130 200",
	"r yellow 90 170 130 36", "r steel 116 70 78 40", "p metal 160 50 240 66 252 180 226 180 216 88 160 78", "c metal 124 58 26", "c dark 124 58 10"
)
New-Icon "shield-box" "gadget" "SHIELD BOX" 0 @(
	"r blue 40 80 320 200", "r steel 30 60 340 44", "p white 140 128 200 110 260 128 250 210 200 258 150 210", "p blue 166 146 200 136 234 146 226 204 200 230 174 204"
)

# --- Vantagens ---
New-Icon "vip" "vip" "VIP" 0 @(
	"p yellow 30 60 120 130 200 20 280 130 370 60 340 250 60 250", "r yellow 60 250 280 44", "c white 30 55 24", "c white 200 22 26",
	"c white 370 55 24", "c red 200 190 30", "c blue 118 200 20", "c green 282 200 20"
)
New-Icon "starter-pack" "starter" "STARTER" -8 @(
	"p steel 40 90 200 70 230 70 230 120 150 126 130 190 96 184 100 130 40 150", "r dark 230 80 90 24", "p dark 160 120 196 118 206 200 176 204",
	"r yellow 190 190 170 130", "r red 262 190 28 130", "p red 276 190 232 150 268 150", "p red 276 190 320 150 284 150"
)

function Get-Cube($x, $y, $size) {
	"r dirt $x $y $size $size"
	"r green $x $y $size $([int]($size * 0.26))"
	"r soil $($x + [int]($size * 0.22)) $($y + [int]($size * 0.5)) $([int]($size * 0.18)) $([int]($size * 0.18))"
	"r soil $($x + [int]($size * 0.62)) $($y + [int]($size * 0.7)) $([int]($size * 0.16)) $([int]($size * 0.16))"
}

New-Icon "more-dirt-1" "dirt" "100 DIRT" 0 @(Get-Cube 100 100 200)
New-Icon "more-dirt-2" "dirt" "150 DIRT" 0 @((Get-Cube 20 150 160) + (Get-Cube 210 150 160))
New-Icon "more-dirt-3" "dirt" "200 DIRT" 0 @((Get-Cube 20 170 150) + (Get-Cube 190 170 150) + (Get-Cube 105 10 150))
New-Icon "2x-dirt" "dirt" "2x DIRT" 0 @(
	@("p wood 225 40 255 60 150 220 120 200", "p wood 215 10 290 55 272 82 200 38", "p metal 100 190 170 236 130 300 60 310 40 250") +
	(Get-Cube 220 200 110) + (Get-Cube 260 90 80)
)
