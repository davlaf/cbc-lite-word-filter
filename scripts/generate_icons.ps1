Add-Type -AssemblyName System.Drawing

function Generate-Icon($size, $path) {
    Write-Host "Generating icon: $path ($size x $size)"
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    
    # Enable high quality rendering
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    
    # CBC Red: #D30C1C
    $redColor = [System.Drawing.Color]::FromArgb(255, 211, 12, 28)
    $redBrush = New-Object System.Drawing.SolidBrush $redColor
    
    # Draw background (rounded square)
    $rect = New-Object System.Drawing.Rectangle 0, 0, $size, $size
    $radius = $size * 0.2
    
    if ($size -gt 4) {
        $path_obj = New-Object System.Drawing.Drawing2D.GraphicsPath
        $path_obj.AddArc(0, 0, $radius*2, $radius*2, 180, 90)
        $path_obj.AddArc($size - $radius*2 - 1, 0, $radius*2, $radius*2, 270, 90)
        $path_obj.AddArc($size - $radius*2 - 1, $size - $radius*2 - 1, $radius*2, $radius*2, 0, 90)
        $path_obj.AddArc(0, $size - $radius*2 - 1, $radius*2, $radius*2, 90, 90)
        $path_obj.CloseAllFigures()
        $g.FillPath($redBrush, $path_obj)
        $path_obj.Dispose()
    } else {
        $g.FillRectangle($redBrush, $rect)
    }
    
    # Font
    $fontSize = [float]($size * 0.6)
    if ($size -le 16) { $fontSize = [float]($size * 0.7) }
    
    $font = New-Object System.Drawing.Font("Arial", $fontSize, [System.Drawing.FontStyle]::Bold)
    
    # Center text
    $format = New-Object System.Drawing.StringFormat
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    
    $layoutRect = New-Object System.Drawing.RectangleF(0, 0, $size, $size)
    $layoutRect.Y = [float]($size * 0.05)
    
    $whiteBrush = [System.Drawing.Brushes]::White
    $g.DrawString("C", $font, $whiteBrush, $layoutRect, $format)
    
    # Save as PNG
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    
    # Cleanup
    $g.Dispose()
    $bmp.Dispose()
    $redBrush.Dispose()
    $font.Dispose()
    $format.Dispose()
}

$currentDir = Get-Location
$iconsDir = Join-Path $currentDir "icons"
if (-not (Test-Path $iconsDir)) {
    New-Item -ItemType Directory -Path $iconsDir
}

Generate-Icon 16 (Join-Path $iconsDir "icon16.png")
Generate-Icon 48 (Join-Path $iconsDir "icon48.png")
Generate-Icon 128 (Join-Path $iconsDir "icon128.png")

Write-Host "Icons generated successfully in $iconsDir"
