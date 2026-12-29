# babylon.ico 를 다시 그린다 (계단식 탑). -Preview 로 256px PNG 저장.
param([string]$Preview)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function New-Tower([int]$size) {
    $bmp = New-Object Drawing.Bitmap $size, $size
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $k = $size / 256.0
    $g.ScaleTransform($k, $k)
    function Color($hex) { [Drawing.ColorTranslator]::FromHtml($hex) }
    function Fill($hex, [float[]]$xy) {
        $pts = for ($i = 0; $i -lt $xy.Count; $i += 2) { New-Object Drawing.PointF $xy[$i], $xy[$i + 1] }
        $b = New-Object Drawing.SolidBrush (Color $hex)
        $g.FillPolygon($b, [Drawing.PointF[]]$pts)
        $b.Dispose()
    }
    # 둥근 남색 배경
    $bg = New-Object Drawing.SolidBrush (Color '#16233F')
    $g.FillEllipse($bg, 2, 2, 252, 252)
    # 4단 탑: 아래 폭, 위 y, 아래 y. 왼쪽은 밝은 면, 오른쪽은 그늘
    foreach ($t in @(@(208, 176, 222), @(162, 130, 176), @(118, 86, 130), @(76, 46, 86))) {
        $w, $top, $bottom = $t
        $l = 128 - $w / 2; $r = 128 + $w / 2
        Fill '#F2C76B' @($l, $bottom, ($l + 10), $top, 128, $top, 128, $bottom)
        Fill '#B9822F' @(128, $bottom, 128, $top, ($r - 10), $top, $r, $bottom)
        Fill '#FFE3A3' @(($l + 10), $top, ($r - 10), $top, ($r - 12), ($top + 7), ($l + 12), ($top + 7))
        # 창문 (작은 크기에서는 생략)
        if ($size -ge 48) {
            $n = [int][Math]::Floor($w / 46)
            for ($i = 0; $i -lt $n; $i++) {
                $cx = 128 + ($i - ($n - 1) / 2) * 34
                Fill '#3A2410' @(($cx - 6), ($bottom - 4), ($cx - 6), ($bottom - 20), $cx, ($bottom - 28), ($cx + 6), ($bottom - 20), ($cx + 6), ($bottom - 4))
            }
        }
    }
    # 꼭대기 빛
    Fill '#7FE7FF' @(128, 12, 142, 30, 128, 46, 114, 30)
    $g.Dispose(); $bg.Dispose()
    $bmp
}

# PNG 여러 크기를 담은 ico
$sizes = 16, 24, 32, 48, 256
$images = foreach ($s in $sizes) {
    $bmp = New-Tower $s; $ms = New-Object IO.MemoryStream
    $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    , $ms.ToArray()
}
$out = New-Object IO.MemoryStream
$w = New-Object IO.BinaryWriter $out
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $dim = [byte]($sizes[$i] % 256)
    $w.Write($dim); $w.Write($dim); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32)
    $w.Write([uint32]$images[$i].Length); $w.Write([uint32]$offset)
    $offset += $images[$i].Length
}
foreach ($img in $images) { $w.Write([byte[]]$img) }
[IO.File]::WriteAllBytes((Join-Path $PSScriptRoot 'babylon.ico'), $out.ToArray())
if ($Preview) { $bmp = New-Tower 256; $bmp.Save($Preview, [Drawing.Imaging.ImageFormat]::Png) }
