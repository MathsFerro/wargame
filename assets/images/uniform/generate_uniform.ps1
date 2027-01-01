# Gera as imagens do uniforme (Shirt e Pants classicos, template de 585x559) nas variantes
# caqui, cinza e VIP (grafite com dourado), na pasta deste script. Uso:
#   powershell -ExecutionPolicy Bypass -File assets/images/uniform/generate_uniform.ps1
# As cores "Base" sao tambem as de SleeveColor e VipSleeveColor, em src/shared/UniformConfig.luau.

Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

function New-Color($r, $g, $b) { [System.Drawing.Color]::FromArgb(255, $r, $g, $b) }

$variants = @{
	khaki = @{
		Base = New-Color 156 140 100
		Shade = New-Color 134 119 83
		Seam = New-Color 108 95 66
		Strap = New-Color 92 84 62
		Belt = New-Color 74 60 42
		Buckle = New-Color 176 168 140
		Boot = New-Color 70 52 36
		Sole = New-Color 38 30 22
		Cuff = New-Color 134 119 83
		CuffSeam = New-Color 108 95 66
	}
	gray = @{
		Base = New-Color 126 129 132
		Shade = New-Color 106 109 113
		Seam = New-Color 82 85 90
		Strap = New-Color 70 72 76
		Belt = New-Color 48 48 52
		Buckle = New-Color 180 182 186
		Boot = New-Color 46 46 48
		Sole = New-Color 24 24 26
		Cuff = New-Color 106 109 113
		CuffSeam = New-Color 82 85 90
	}
	# Cinto, alcas e punhos dourados
	vip = @{
		Base = New-Color 46 48 54
		Shade = New-Color 36 38 43
		Seam = New-Color 24 25 29
		Strap = New-Color 255 198 36
		Belt = New-Color 255 198 36
		Buckle = New-Color 255 228 140
		Boot = New-Color 28 28 32
		Sole = New-Color 14 14 16
		Cuff = New-Color 255 198 36
		CuffSeam = New-Color 186 138 18
	}
}

# Canto superior esquerdo, largura e altura de cada face no template. "R" e "L" sao os lados
# direito e esquerdo do personagem
$torso = @{
	Up = @(231, 8, 128, 64)
	Front = @(231, 74, 128, 128)
	Down = @(231, 204, 128, 64)
	R = @(165, 74, 64, 128)
	L = @(361, 74, 64, 128)
	Back = @(427, 74, 128, 128)
}
# Braco ou perna direitos, no lado esquerdo do template
$rightLimb = @{
	Up = @(217, 289, 64, 64)
	Down = @(217, 485, 64, 64)
	L = @(19, 355, 64, 128)
	Back = @(85, 355, 64, 128)
	R = @(151, 355, 64, 128)
	Front = @(217, 355, 64, 128)
}
$leftLimb = @{
	Up = @(308, 289, 64, 64)
	Down = @(308, 485, 64, 64)
	Front = @(308, 355, 64, 128)
	L = @(374, 355, 64, 128)
	Back = @(440, 355, 64, 128)
	R = @(506, 355, 64, 128)
}
$sides = @("Front", "Back", "R", "L")

# Retangulo em coordenadas da face
function Fill-Area($graphics, $face, $color, $x, $y, $width, $height) {
	$brush = New-Object System.Drawing.SolidBrush $color
	$graphics.FillRectangle($brush, $face[0] + $x, $face[1] + $y, $width, $height)
	$brush.Dispose()
}

function Fill-Face($graphics, $face, $color) {
	Fill-Area $graphics $face $color 0 0 $face[2] $face[3]
}

function Add-Belt($graphics, $palette) {
	foreach ($name in $sides) {
		$face = $torso[$name]
		Fill-Area $graphics $face $palette.Belt 0 108 $face[2] 14
		Fill-Area $graphics $face $palette.Seam 0 122 $face[2] 2
	}
	Fill-Area $graphics $torso.Front $palette.Buckle 54 107 20 16
	Fill-Area $graphics $torso.Front $palette.Belt 58 111 12 8
}

function Add-Pocket($graphics, $face, $palette, $x, $y, $width, $height) {
	Fill-Area $graphics $face $palette.Seam $x $y $width $height
	Fill-Area $graphics $face $palette.Shade ($x + 2) ($y + 2) ($width - 4) ($height - 4)
	# Aba e botao
	Fill-Area $graphics $face $palette.Seam $x ($y + 9) $width 2
	Fill-Area $graphics $face $palette.Buckle ($x + [int]($width / 2) - 2) ($y + 7) 5 5
}

function Draw-Shirt($graphics, $palette) {
	foreach ($face in $torso.Values) { Fill-Face $graphics $face $palette.Base }

	# Gola e carcela
	Fill-Area $graphics $torso.Front $palette.Shade 44 0 40 8
	Fill-Area $graphics $torso.Front $palette.Seam 52 8 24 4
	Fill-Area $graphics $torso.Front $palette.Seam 58 12 12 4
	Fill-Area $graphics $torso.Front $palette.Seam 63 16 2 92
	foreach ($y in @(28, 56, 84)) { Fill-Area $graphics $torso.Front $palette.Buckle 61 $y 5 5 }
	Fill-Area $graphics $torso.Back $palette.Shade 40 0 48 6

	Add-Pocket $graphics $torso.Front $palette 31 30 26 34
	Add-Pocket $graphics $torso.Front $palette 71 30 26 34

	# Alcas da mochila: sobem pela frente, passam pelos ombros e somem atras dela
	foreach ($x in @(13, 101)) {
		Fill-Area $graphics $torso.Front $palette.Strap $x 0 14 108
		Fill-Area $graphics $torso.Front $palette.Buckle ($x + 2) 66 10 6
		Fill-Area $graphics $torso.Up $palette.Strap $x 0 14 64
		Fill-Area $graphics $torso.Back $palette.Strap $x 0 14 40
	}

	Add-Belt $graphics $palette

	foreach ($limb in @($rightLimb, $leftLimb)) {
		# A face de baixo e o fim das laterais ficam transparentes: e a mao, na cor da pele
		Fill-Face $graphics $limb.Up $palette.Base
		foreach ($name in $sides) {
			Fill-Area $graphics $limb[$name] $palette.Base 0 0 64 106
			# Punho
			Fill-Area $graphics $limb[$name] $palette.CuffSeam 0 94 64 2
			Fill-Area $graphics $limb[$name] $palette.Cuff 0 96 64 10
			# Costura do cotovelo
			Fill-Area $graphics $limb[$name] $palette.Shade 0 62 64 3
		}
	}
}

function Draw-Pants($graphics, $palette) {
	foreach ($face in $torso.Values) { Fill-Face $graphics $face $palette.Base }
	Add-Belt $graphics $palette

	foreach ($limb in @($rightLimb, $leftLimb)) {
		Fill-Face $graphics $limb.Up $palette.Base
		Fill-Face $graphics $limb.Down $palette.Sole
		foreach ($name in $sides) {
			$face = $limb[$name]
			Fill-Area $graphics $face $palette.Base 0 0 64 94
			# Joelho
			Fill-Area $graphics $face $palette.Shade 0 66 64 3
			# Barra da calca sobre a bota
			Fill-Area $graphics $face $palette.Seam 0 90 64 4
			Fill-Area $graphics $face $palette.Boot 0 94 64 34
			Fill-Area $graphics $face $palette.Sole 0 120 64 8
		}

		# Bolso da frente
		Fill-Area $graphics $limb.Front $palette.Seam 8 14 48 2
		# Cadarco
		foreach ($y in @(98, 105, 112)) {
			Fill-Area $graphics $limb.Front $palette.Buckle 24 $y 16 2
		}
	}

	# Bolso lateral, do lado de fora de cada perna
	Add-Pocket $graphics $rightLimb.R $palette 10 32 44 32
	Add-Pocket $graphics $leftLimb.L $palette 10 32 44 32
}

function Save-Image($path, $palette, $draw) {
	$bitmap = New-Object System.Drawing.Bitmap 585, 559
	$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$graphics.Clear([System.Drawing.Color]::Transparent)
	& $draw $graphics $palette
	$graphics.Dispose()
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$bitmap.Dispose()
	Write-Output $path
}

foreach ($variant in $variants.Keys) {
	$palette = $variants[$variant]
	Save-Image (Join-Path $PSScriptRoot "shirt_$variant.png") $palette ${function:Draw-Shirt}
	Save-Image (Join-Path $PSScriptRoot "pants_$variant.png") $palette ${function:Draw-Pants}
}
