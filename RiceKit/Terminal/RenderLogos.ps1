Add-Type -AssemblyName System.Drawing
$source=[Drawing.Bitmap]::new("$PSScriptRoot\portraits.png")
$edge=[int]($source.Width/2)
$esc=[char]27
foreach($index in 0..3){
 foreach($size in 28,40){
  $img=[Drawing.Bitmap]::new($size,$size)
  $g=[Drawing.Graphics]::FromImage($img)
  $g.InterpolationMode='HighQualityBicubic'
  $g.DrawImage($source,[Drawing.Rectangle]::new(0,0,$size,$size),[int](($index%2)*$edge),[int]([math]::Floor($index/2)*$edge),$edge,$edge,[Drawing.GraphicsUnit]::Pixel)
  $g.Dispose()
  $lines=for($y=0;$y -lt $size;$y+=2){
   $s=''
   for($x=0;$x -lt $size;$x++){
    $a=$img.GetPixel($x,$y);$b=$img.GetPixel($x,$y+1)
    $fg=if($a.R -lt 27 -and $a.G -lt 26 -and $a.B -gt 19 -and $a.B -lt 50){'39'}else{"38;2;$($a.R);$($a.G);$($a.B)"}
    $bg=if($b.R -lt 27 -and $b.G -lt 26 -and $b.B -gt 19 -and $b.B -lt 50){'49'}else{"48;2;$($b.R);$($b.G);$($b.B)"}
    if($fg -eq '39' -and $bg -eq '49'){$s+="$esc[0m "}else{$s+="$esc[$fg;${bg}m$([char]0x2580)"}
   }
   "$s$esc[0m"
  }
  [IO.File]::WriteAllText("$PSScriptRoot\logos\$index-$size.ans",($lines -join "`n"));$img.Dispose()
 }
}
$source.Dispose()
