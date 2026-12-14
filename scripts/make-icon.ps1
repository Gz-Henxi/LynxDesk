# 生成 LynxDesk 图标：app\lynxdesk.ico（16～256 共 10 个尺寸，PNG 压缩）
# 造型：白色圆角底板上一台黑色线条显示器，上方两只带毛尖的猞猁耳朵（黑白极简）。
# 用 GDI+ 按 96×96 坐标画，4 倍超采样后缩小。
# 大图（≥64）细线 + 底座；中图（32～48）加粗；小图（≤24）再加粗、去底座，让耳朵和屏幕在 16 像素下也分得清
param([string]$Out = (Join-Path $PSScriptRoot '..\app\lynxdesk.ico'), [string]$PngDir = '')
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

function New-RoundPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $p = New-Object Drawing.Drawing2D.GraphicsPath
  $d = 2 * $r
  $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure(); return $p
}
function C([string]$hex, [int]$a = 255) { $c = [Drawing.ColorTranslator]::FromHtml($hex); [Drawing.Color]::FromArgb($a, $c) }
function P([float[]]$xy) {
  $pts = for ($i = 0; $i -lt $xy.Count; $i += 2) { New-Object Drawing.PointF $xy[$i], $xy[$i + 1] }
  return , [Drawing.PointF[]]$pts
}

function Draw-Icon([int]$size) {
  $ss = 4; $S = $size * $ss
  $bmp = New-Object Drawing.Bitmap $S, $S, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.Clear([Drawing.Color]::Transparent)
  $g.ScaleTransform($S / 96.0, $S / 96.0)
  $variant = if ($size -le 24) { 'small' } elseif ($size -le 48) { 'mid' } else { 'big' }
  $ink = C '#111111'
  # 底板：白色，加一圈淡边，放在浅色任务栏上也看得出边界
  $g.FillPath((New-Object Drawing.SolidBrush (C '#FFFFFF')), (New-RoundPath 0 0 96 96 24))
  $edgeW = if ($variant -eq 'small') { 3 } else { 1.5 }
  $edgeA = if ($variant -eq 'small') { 60 } else { 30 }
  $g.DrawPath((New-Object Drawing.Pen (C '#000000' $edgeA), $edgeW), (New-RoundPath ($edgeW / 2) ($edgeW / 2) (96 - $edgeW) (96 - $edgeW) (24 - $edgeW / 2)))
  # 耳朵（左、右）、毛尖、屏幕框、底座
  switch ($variant) {
    'big'   { $earL = @(22, 34, 27, 15, 39, 30); $tuft = 2.6; $tl = 7;  $fr = @(17, 30, 62, 40, 9, 6);  $stand = @(37, 80, 59, 6) }
    'mid'   { $earL = @(19, 36, 25, 13, 39, 31); $tuft = 3.4; $tl = 6;  $fr = @(14, 31, 68, 44, 10, 8); $stand = @(36, 85, 60, 8) }
    'small' { $earL = @(14, 40, 22, 9, 40, 33);  $tuft = 0;   $tl = 0;  $fr = @(10, 33, 76, 50, 11, 11); $stand = $null }
  }
  $earR = @((96 - $earL[0]), $earL[1], (96 - $earL[2]), $earL[3], (96 - $earL[4]), $earL[5])
  $earPen = New-Object Drawing.Pen $ink, 3; $earPen.LineJoin = 'Round'
  foreach ($e in @($earL, $earR)) {
    $pts = P $e
    $g.FillPolygon((New-Object Drawing.SolidBrush $ink), $pts); $g.DrawPolygon($earPen, $pts)
  }
  if ($tuft -gt 0) {
    $tp = New-Object Drawing.Pen $ink, $tuft; $tp.StartCap = 'Round'; $tp.EndCap = 'Round'
    $g.DrawLine($tp, $earL[2], $earL[3], ($earL[2] - 0.7), ($earL[3] - $tl))
    $g.DrawLine($tp, $earR[2], $earR[3], ($earR[2] + 0.7), ($earR[3] - $tl))
  }
  # 屏幕内部填白，盖住耳朵伸进框里的部分
  $g.FillPath((New-Object Drawing.SolidBrush (C '#FFFFFF')), (New-RoundPath $fr[0] $fr[1] $fr[2] $fr[3] $fr[4]))
  $pen = New-Object Drawing.Pen $ink, $fr[5]
  $g.DrawPath($pen, (New-RoundPath $fr[0] $fr[1] $fr[2] $fr[3] $fr[4]))
  if ($stand) {
    $sp = New-Object Drawing.Pen $ink, $stand[3]; $sp.StartCap = 'Round'; $sp.EndCap = 'Round'
    $g.DrawLine($sp, $stand[0], $stand[1], $stand[2], $stand[1])
  }
  $g.Dispose()
  # 缩到目标尺寸
  $dst = New-Object Drawing.Bitmap $size, $size, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g2 = [Drawing.Graphics]::FromImage($dst)
  $g2.InterpolationMode = 'HighQualityBicubic'; $g2.PixelOffsetMode = 'HighQuality'; $g2.CompositingQuality = 'HighQuality'
  $g2.Clear([Drawing.Color]::Transparent)
  $ia = New-Object Drawing.Imaging.ImageAttributes; $ia.SetWrapMode('TileFlipXY')
  $g2.DrawImage($bmp, (New-Object Drawing.Rectangle 0, 0, $size, $size), 0, 0, $S, $S, 'Pixel', $ia)
  $g2.Dispose(); $bmp.Dispose()
  $ms = New-Object IO.MemoryStream; $dst.Save($ms, [Drawing.Imaging.ImageFormat]::Png)
  if ($PngDir) { $dst.Save((Join-Path $PngDir "LynxDesk-$size.png"), [Drawing.Imaging.ImageFormat]::Png) }
  $dst.Dispose(); return , $ms.ToArray()
}

$sizes = 16, 20, 24, 32, 40, 48, 64, 96, 128, 256
$pngs = foreach ($s in $sizes) { , (Draw-Icon $s) }
$ms = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter $ms
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$off = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
  $s = $sizes[$i]; $b = if ($s -ge 256) { 0 } else { $s }
  $w.Write([byte]$b); $w.Write([byte]$b); $w.Write([byte]0); $w.Write([byte]0)
  $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$pngs[$i].Length); $w.Write([uint32]$off)
  $off += $pngs[$i].Length
}
foreach ($p in $pngs) { $w.Write($p) }
$w.Flush(); [IO.File]::WriteAllBytes([IO.Path]::GetFullPath($Out), $ms.ToArray())
"已生成 $([IO.Path]::GetFullPath($Out))（$($ms.Length) 字节，$($sizes.Count) 个尺寸）"
