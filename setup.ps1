# 新しいPCへのソフト一括インストール（winget）
#
# 管理者の PowerShell で実行する:
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1
#
# 今のPC（2026-12 時点）と同じ入り方になるものだけを載せている。
#   $machine : システム全体にインストール（--scope machine）
#   $user    : ユーザー単位のインストーラーしかないもの（MSIX を含む）
#   $store   : Microsoft Store から（今のPCでも Store 版）
# 1行に「ID [winget install の追加オプション]」を書く。
#
# 載せていないもの:
#   Python 3.10 (Store 版) … Store での配布が終わっている。どれを入れるか別途決める
#   Windows Terminal       … Windows 11 には最初から入っている

$machine = @(
    # ブラウザ・メール
    'Google.Chrome'
    'Mozilla.Firefox.ja'
    'Mozilla.Thunderbird.ESR.ja'

    # 研究・文書
    'DigitalScholar.Zotero'
    'Obsidian.Obsidian'
    'Adobe.Acrobat.Reader.64-bit'
    'SumatraPDF.SumatraPDF'
    'Inkscape.Inkscape --installer-type nullsoft'   # 今のPCと同じ exe 版
    'GIMP.GIMP.3'
    'IrfanSkiljan.IrfanView'
    'Gephi.Gephi'

    # 開発
    'Git.Git'
    'Microsoft.VisualStudioCode'
    'PuTTY.PuTTY'
    'Oracle.JavaRuntimeEnvironment'

    # ユーティリティ・同期
    '7zip.7zip --installer-type exe'                # 指定しないと MSI 版になる
    'KeePassXCTeam.KeePassXC'
    'Tailscale.Tailscale --installer-type wix'      # 今のPCと同じ MSI 版
    'RealVNC.VNCViewer'
    'Google.GoogleDrive'
)

$user = @(
    'Zoom.Zoom.EXE'                                 # システム全体版は別ID（Zoom.Zoom）
    'Microsoft.Teams --installer-type msix'
    'Anthropic.Claude --installer-type msix'
)

$store = @(
    '9WZDNCRDK3WP'      # Slack
    'XPDC2RH70K22MN'    # Discord
    '9PLM9XGG6VKS'      # ChatGPT
    '9PC3H3V7Q9CH'      # Rufus
    '9NCBCSZSJRSB'      # Spotify
    '9PDJ8X9SPF2K'      # foobar2000 classic（1.x 系）
)

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators')
if (-not $admin) {
    Write-Host '管理者の PowerShell で実行してください' -ForegroundColor Red
    exit 1
}

$failed = @()
function Invoke-WingetInstall([string]$line, [string[]]$opts) {
    $id, $extra = $line -split '\s+'
    Write-Host "==> $line" -ForegroundColor Cyan
    winget install --id $id --exact @extra @opts --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { $script:failed += $line }
}

foreach ($line in $machine) { Invoke-WingetInstall $line '--scope', 'machine' }
foreach ($line in $user)    { Invoke-WingetInstall $line }
foreach ($line in $store)   { Invoke-WingetInstall $line '--source', 'msstore' }

if ($failed) {
    Write-Host "`n失敗またはスキップ:" -ForegroundColor Yellow
    $failed | ForEach-Object { Write-Host "  $_" }
} else {
    Write-Host "`nすべて完了" -ForegroundColor Green
}
