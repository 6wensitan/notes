# 自动生成 _sidebar.md：扫描笔记文件夹，按目录结构生成网页左侧目录
# 由 同步.bat 自动调用，也可以单独运行
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$skipDirs = @('.git', 'lib', 'assets', 'node_modules')
$utf8 = New-Object System.Text.UTF8Encoding $false

# 读取文档的第一个一级标题作为显示名；没有就用文件名
function Get-Title($file) {
  foreach ($line in [System.IO.File]::ReadLines($file.FullName, $utf8)) {
    if ($line -match '^#\s+(.+?)\s*$') { return ($Matches[1] -replace '[\[\]]', '') }
  }
  return [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
}

# 转成网页用的绝对路径（以 / 开头，配合 relativePath: true 使用）：反斜杠换成斜杠，空格转义
function Get-Link($fullPath) {
  $rel = $fullPath.Substring($root.Length).TrimStart('\', '/') -replace '\\', '/'
  return ('/' + ($rel -replace ' ', '%20'))
}

function Add-Dir($dir, $indent, $lines) {
  $files = @(Get-ChildItem -LiteralPath $dir.FullName -File |
    Where-Object { $_.Extension -eq '.md' -and $_.Name -notlike '_*' -and $_.Name -ne 'README.md' } |
    Sort-Object Name)
  $subs = @(Get-ChildItem -LiteralPath $dir.FullName -Directory |
    Where-Object { $skipDirs -notcontains $_.Name -and $_.Name -notlike '.*' -and $_.Name -notlike '_*' } |
    Sort-Object Name)

  foreach ($f in $files) {
    $lines.Add("$indent- [$(Get-Title $f)]($(Get-Link $f.FullName))")
  }
  foreach ($d in $subs) {
    $hasMd = @(Get-ChildItem -LiteralPath $d.FullName -Recurse -File | Where-Object { $_.Extension -eq '.md' }).Count -gt 0
    if (-not $hasMd) { continue }
    if (Test-Path -LiteralPath (Join-Path $d.FullName 'README.md')) {
      $lines.Add("$indent- [$($d.Name)]($(Get-Link $d.FullName)/)")
    } else {
      $lines.Add("$indent- $($d.Name)")
    }
    Add-Dir $d "$indent  " $lines
  }
}

$lines = New-Object 'System.Collections.Generic.List[string]'
$lines.Add('- [首页](/)')
Add-Dir (Get-Item -LiteralPath $root) '' $lines

$out = Join-Path $root '_sidebar.md'
$text = ($lines -join "`n") + "`n"
$old = ''
if (Test-Path -LiteralPath $out) { $old = [System.IO.File]::ReadAllText($out, $utf8) -replace "`r`n", "`n" }
if ($old -ne $text) {
  [System.IO.File]::WriteAllText($out, $text, $utf8)
  Write-Host "网页目录已更新（共 $($lines.Count - 1) 项）"
} else {
  Write-Host "网页目录无变化"
}
