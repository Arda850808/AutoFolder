# ============================================================
#  AutoFolder - Otomatik Dosya Duzenleyici
#  Hicbir ek program gerektirmez. Windows 7+ uzerinde calisir.
# ============================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Konsol penceresini gizle
Add-Type -Name Win32 -Namespace Native -MemberDefinition @"
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
"@
$consoleHwnd = [Native.Win32]::GetConsoleWindow()
if ($consoleHwnd -ne [IntPtr]::Zero) {
    [Native.Win32]::ShowWindow($consoleHwnd, 0) | Out-Null
}

[System.Windows.Forms.Application]::EnableVisualStyles()

# region ===== TEMA =====
$BgPrimary = [System.Drawing.Color]::FromArgb(22, 22, 35)
$BgSecondary = [System.Drawing.Color]::FromArgb(32, 32, 50)
$BgTertiary = [System.Drawing.Color]::FromArgb(42, 42, 64)
$Accent = [System.Drawing.Color]::FromArgb(124, 58, 237)
$AccentHover = [System.Drawing.Color]::FromArgb(147, 85, 255)
$AccentDark = [System.Drawing.Color]::FromArgb(90, 40, 180)
$Success = [System.Drawing.Color]::FromArgb(16, 185, 129)
$Warning = [System.Drawing.Color]::FromArgb(245, 158, 11)
$ErrorColor = [System.Drawing.Color]::FromArgb(239, 68, 68)
$TextPrimary = [System.Drawing.Color]::FromArgb(226, 232, 240)
$TextSecondary = [System.Drawing.Color]::FromArgb(140, 150, 170)
$Border = [System.Drawing.Color]::FromArgb(55, 55, 80)
# endregion

# region ===== DARK MENU RENDERER =====
Add-Type -ReferencedAssemblies @('System.Windows.Forms', 'System.Drawing') -TypeDefinition @"
using System;
using System.Drawing;
using System.Windows.Forms;

public class DarkMenuRenderer : ToolStripRenderer {
    static Color BgBar    = Color.FromArgb(32,  32,  50);
    static Color BgDrop   = Color.FromArgb(28,  28,  44);
    static Color BgHover  = Color.FromArgb(124, 58, 237);
    static Color FgNormal = Color.FromArgb(226, 232, 240);
    static Color FgDim    = Color.FromArgb(140, 150, 170);
    static Color FgRed    = Color.FromArgb(239, 68,  68);
    static Color Sep      = Color.FromArgb(55,  55,  80);
    static Color Border   = Color.FromArgb(55,  55,  80);

    // Menunun kendi arkaplan rengi (bar)
    protected override void OnRenderToolStripBackground(ToolStripRenderEventArgs e) {
        Color bg = (e.ToolStrip is MenuStrip) ? BgBar : BgDrop;
        e.Graphics.Clear(bg);
    }

    // Sol kenardaki ikon marjini
    protected override void OnRenderImageMargin(ToolStripRenderEventArgs e) {
        e.Graphics.Clear(BgDrop);
    }

    // Menunun dis cercevesi
    protected override void OnRenderToolStripBorder(ToolStripRenderEventArgs e) {
        if (e.ToolStrip is MenuStrip) return;
        using (Pen p = new Pen(Border)) {
            e.Graphics.DrawRectangle(p, 0, 0, e.ToolStrip.Width - 1, e.ToolStrip.Height - 1);
        }
    }

    // Her menu ogesinin arkaplan rengi
    protected override void OnRenderMenuItemBackground(ToolStripItemRenderEventArgs e) {
        var r = new Rectangle(2, 1, e.Item.Width - 4, e.Item.Height - 2);
        if (e.Item.Selected || e.Item.Pressed) {
            using (var b = new SolidBrush(BgHover)) {
                using (var g2 = new System.Drawing.Drawing2D.GraphicsPath()) {
                    int radius = 4;
                    g2.AddArc(r.X, r.Y, radius * 2, radius * 2, 180, 90);
                    g2.AddArc(r.Right - radius * 2, r.Y, radius * 2, radius * 2, 270, 90);
                    g2.AddArc(r.Right - radius * 2, r.Bottom - radius * 2, radius * 2, radius * 2, 0, 90);
                    g2.AddArc(r.X, r.Bottom - radius * 2, radius * 2, radius * 2, 90, 90);
                    g2.CloseFigure();
                    e.Graphics.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
                    e.Graphics.FillPath(b, g2);
                }
            }
        } else {
            Color bg = (e.Item.Owner is MenuStrip) ? BgBar : BgDrop;
            using (var b = new SolidBrush(bg))
                e.Graphics.FillRectangle(b, new Rectangle(0, 0, e.Item.Width, e.Item.Height));
        }
    }

    // Metin rengi
    protected override void OnRenderItemText(ToolStripItemTextRenderEventArgs e) {
        if (!e.Item.Enabled) {
            e.TextColor = FgDim;
        } else if (e.Item.ForeColor.R > 200 && e.Item.ForeColor.G < 100 && e.Item.ForeColor.B < 100) {
            // Kirmizimsi renkler (Kapat) korunsun
            e.TextColor = e.Item.ForeColor;
        } else {
            e.TextColor = FgNormal;
        }
        base.OnRenderItemText(e);
    }

    // Ayirac cizgi
    protected override void OnRenderSeparator(ToolStripSeparatorRenderEventArgs e) {
        int y = e.Item.Height / 2;
        using (var p = new Pen(Sep)) {
            e.Graphics.DrawLine(p, 8, y, e.Item.Width - 8, y);
        }
    }

    // Alt menu ok isareti
    protected override void OnRenderArrow(ToolStripArrowRenderEventArgs e) {
        e.ArrowColor = FgDim;
        base.OnRenderArrow(e);
    }
}
"@
# endregion DARK MENU RENDERER

$FontTitle = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
$FontSubtitle = New-Object System.Drawing.Font("Segoe UI", 9)
$FontNormal = New-Object System.Drawing.Font("Segoe UI", 9.5)
$FontBold = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$FontSmall = New-Object System.Drawing.Font("Segoe UI", 8.5)
$FontBtn = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$FontLog = New-Object System.Drawing.Font("Cascadia Mono,Consolas,Courier New", 9)
# endregion

# region ===== KATEGORI TANIMLARI =====
$script:SourceFolder = [Environment]::GetFolderPath('Desktop')

$script:Categories = [ordered]@{
    "Belgeler"         = @{
        Extensions = @(".doc", ".docx", ".pdf", ".txt", ".rtf", ".odt", ".pptx", ".ppt", ".pages", ".epub", ".djvu", ".md")
        Target     = [Environment]::GetFolderPath('MyDocuments')
        Label      = "Belgelerim"
    }
    "Tablolar (Excel)" = @{
        Extensions = @(".xls", ".xlsx", ".csv", ".xlsm", ".xlsb", ".ods")
        Target     = (Join-Path $env:USERPROFILE "Downloads")
        Label      = "Indirilenler"
    }
    "Gorseller"        = @{
        Extensions = @(".jpg", ".jpeg", ".png", ".gif", ".bmp", ".svg", ".ico", ".webp", ".tiff", ".tif", ".raw", ".psd", ".ai")
        Target     = [Environment]::GetFolderPath('MyPictures')
        Label      = "Resimlerim"
    }
    "Muzik & Ses"      = @{
        Extensions = @(".mp3", ".wav", ".flac", ".aac", ".ogg", ".wma", ".m4a", ".opus", ".mid", ".midi", ".amr")
        Target     = [Environment]::GetFolderPath('MyMusic')
        Label      = "Muziklerim"
    }
    "Videolar"         = @{
        Extensions = @(".mp4", ".avi", ".mkv", ".mov", ".wmv", ".flv", ".webm", ".m4v", ".mpg", ".mpeg", ".3gp")
        Target     = [Environment]::GetFolderPath('MyVideos')
        Label      = "Videolarim"
    }
    "Sikistirilmis"    = @{
        Extensions = @(".zip", ".rar", ".7z", ".tar", ".gz", ".bz2", ".xz")
        Target     = (Join-Path $env:USERPROFILE "Downloads")
        Label      = "Indirilenler"
    }
}
# endregion

# region ===== YARDIMCI FONKSIYONLAR =====
function Write-Log {
    param([string]$Text, [string]$Type = "Info")
    $color = switch ($Type) {
        "Success" { $Success }
        "Error" { $ErrorColor }
        "Warning" { $Warning }
        default { $TextSecondary }
    }
    $rtb = $script:LogBox
    $rtb.SelectionStart = $rtb.TextLength
    $rtb.SelectionLength = 0
    $rtb.SelectionColor = $color
    $timestamp = Get-Date -Format "HH:mm:ss"
    $rtb.AppendText("[$timestamp] $Text`r`n")
    $rtb.ScrollToCaret()
}

function Start-Organize {
    $src = $script:SourceFolder
    if (-not (Test-Path $src)) {
        Write-Log "HATA: Kaynak klasor bulunamadi - $src" "Error"
        return
    }

    $files = Get-ChildItem -Path $src -File -ErrorAction SilentlyContinue
    if ($null -eq $files -or $files.Count -eq 0) {
        Write-Log "Kaynak klasorde dosya bulunamadi." "Warning"
        return
    }

    # Eslesecek dosyalari say
    $matchCount = 0
    foreach ($f in $files) {
        $ext = $f.Extension.ToLower()
        foreach ($cat in $script:Categories.GetEnumerator()) {
            if ($cat.Value.Extensions -contains $ext) { $matchCount++; break }
        }
    }

    if ($matchCount -eq 0) {
        Write-Log "Duzenlenecek dosya bulunamadi." "Warning"
        return
    }

    $confirm = [System.Windows.Forms.MessageBox]::Show(
        "$matchCount dosya duzenlenmek uzere.`nDevam etmek istiyor musunuz?",
        "AutoFolder - Onay",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question
    )
    if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) {
        Write-Log "Islem iptal edildi." "Warning"
        return
    }

    Write-Log ("=" * 48) "Info"
    Write-Log "Duzenleme baslatiliyor..." "Info"
    Write-Log "Kaynak: $src" "Info"
    Write-Log ("=" * 48) "Info"

    $moved = 0
    $skipped = 0
    $errors = 0

    foreach ($file in $files) {
        $ext = $file.Extension.ToLower()
        $didMove = $false

        foreach ($cat in $script:Categories.GetEnumerator()) {
            if ($cat.Value.Extensions -contains $ext) {
                $targetDir = $cat.Value.Target
                if (-not (Test-Path $targetDir)) {
                    New-Item -Path $targetDir -ItemType Directory -Force | Out-Null
                }

                $destFile = Join-Path $targetDir $file.Name

                # Ayni isimli dosya varsa numarandir
                if (Test-Path $destFile) {
                    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
                    $counter = 1
                    do {
                        $newName = "$baseName ($counter)$ext"
                        $destFile = Join-Path $targetDir $newName
                        $counter++
                    } while (Test-Path $destFile)
                }

                try {
                    Move-Item -Path $file.FullName -Destination $destFile -Force
                    $shortTarget = $cat.Value.Label
                    Write-Log "  TASINDI: $($file.Name) -> $shortTarget" "Success"
                    $moved++
                }
                catch {
                    Write-Log "  HATA: $($file.Name) - $_" "Error"
                    $errors++
                }
                $didMove = $true
                break
            }
        }
        if (-not $didMove) { $skipped++ }
    }

    Write-Log ("=" * 48) "Info"
    Write-Log "Duzenleme tamamlandi!" "Success"
    Write-Log "  Tasinan: $moved | Atlanan: $skipped | Hata: $errors" "Info"
    $script:StatusLabel.Text = "Son islem: $moved dosya tasindi"
}
# endregion

# region ===== TRAY ICON (SYSTEM TRAY) =====
$script:TrayIcon = New-Object System.Windows.Forms.NotifyIcon
$script:TrayIcon.Text = "AutoFolder"
$script:TrayIcon.Visible = $false

# Ikon olustur (programatik olarak, dis dosya gerekmez)
$iconBmp = New-Object System.Drawing.Bitmap(32, 32)
$g = [System.Drawing.Graphics]::FromImage($iconBmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::Transparent)
# Klasor govdesi
$folderBrush = New-Object System.Drawing.SolidBrush($Accent)
$g.FillRectangle($folderBrush, 2, 10, 28, 20)
# Klasor kulakcigi
$g.FillRectangle($folderBrush, 2, 6, 14, 6)
# Beyaz dosya simgesi
$fileBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$g.FillRectangle($fileBrush, 10, 14, 12, 12)
$g.Dispose()
$iconHandle = $iconBmp.GetHicon()
$script:TrayIcon.Icon = [System.Drawing.Icon]::FromHandle($iconHandle)

# Tray menu
$trayMenu = New-Object System.Windows.Forms.ContextMenuStrip
$trayMenu.BackColor = $BgSecondary
$trayMenu.ForeColor = $TextPrimary
$trayMenu.Font = $FontNormal
$trayMenu.Renderer = New-Object DarkMenuRenderer

$trayItemOrganize = New-Object System.Windows.Forms.ToolStripMenuItem("Oto Duzen")
$trayItemOrganize.ForeColor = $TextPrimary
$trayItemOrganize.Add_Click({ Start-Organize })
$trayMenu.Items.Add($trayItemOrganize) | Out-Null

$trayMenu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$trayItemExit = New-Object System.Windows.Forms.ToolStripMenuItem("Kapat")
$trayItemExit.ForeColor = $ErrorColor
$trayItemExit.Add_Click({
        $script:TrayIcon.Visible = $false
        $script:TrayIcon.Dispose()
        [System.Windows.Forms.Application]::Exit()
    })
$trayMenu.Items.Add($trayItemExit) | Out-Null

$script:TrayIcon.ContextMenuStrip = $trayMenu

# Tray ikona cift tiklayinca formu goster
$script:TrayIcon.Add_DoubleClick({
        $script:MainForm.Show()
        $script:MainForm.WindowState = 'Normal'
        $script:MainForm.Activate()
        $script:TrayIcon.Visible = $false
    })
# endregion

# region ===== ANA FORM =====
$script:MainForm = New-Object System.Windows.Forms.Form
$form = $script:MainForm
$form.Text = "AutoFolder"
$form.Size = New-Object System.Drawing.Size(740, 700)
$form.MinimumSize = $form.Size
$form.StartPosition = 'CenterScreen'
$form.BackColor = $BgPrimary
$form.ForeColor = $TextPrimary
$form.Font = $FontNormal
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.Icon = $script:TrayIcon.Icon

# Kapatinca tray'e gonder
$form.Add_FormClosing({
        param($s, $e)
        $e.Cancel = $true
        $form.Hide()
        $script:TrayIcon.Visible = $true
        $script:TrayIcon.ShowBalloonTip(
            2000,
            "AutoFolder",
            "Uygulama arka planda calismaya devam ediyor.",
            [System.Windows.Forms.ToolTipIcon]::Info
        )
    })
# endregion

# region ===== MENU STRIP =====
$menuStrip = New-Object System.Windows.Forms.MenuStrip
$menuStrip.BackColor = $BgSecondary
$menuStrip.ForeColor = $TextPrimary
$menuStrip.Font = $FontNormal
$menuStrip.Padding = New-Object System.Windows.Forms.Padding(8, 4, 0, 4)
$menuStrip.Renderer = New-Object DarkMenuRenderer

# -- Dosya --
$menuFile = New-Object System.Windows.Forms.ToolStripMenuItem("Dosya")
$menuFile.ForeColor = $TextPrimary

$menuHide = New-Object System.Windows.Forms.ToolStripMenuItem("Gizle (Tray)")
$menuHide.ForeColor = $TextPrimary
$menuHide.ShortcutKeys = [System.Windows.Forms.Keys]::Control -bor [System.Windows.Forms.Keys]::H
$menuHide.Add_Click({
        $form.Hide()
        $script:TrayIcon.Visible = $true
    })
$menuFile.DropDownItems.Add($menuHide) | Out-Null

$menuFile.DropDownItems.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

$menuExit = New-Object System.Windows.Forms.ToolStripMenuItem("Cikis")
$menuExit.ForeColor = $TextPrimary
$menuExit.ShortcutKeys = [System.Windows.Forms.Keys]::Alt -bor [System.Windows.Forms.Keys]::F4
$menuExit.Add_Click({
        $script:TrayIcon.Visible = $false
        $script:TrayIcon.Dispose()
        $form.Dispose()
        [System.Windows.Forms.Application]::Exit()
    })
$menuFile.DropDownItems.Add($menuExit) | Out-Null

# -- Islemler --
$menuActions = New-Object System.Windows.Forms.ToolStripMenuItem("Islemler")
$menuActions.ForeColor = $TextPrimary

$menuOrganize = New-Object System.Windows.Forms.ToolStripMenuItem("Duzenle")
$menuOrganize.ForeColor = $TextPrimary
$menuOrganize.ShortcutKeys = [System.Windows.Forms.Keys]::F5
$menuOrganize.Add_Click({ Start-Organize })
$menuActions.DropDownItems.Add($menuOrganize) | Out-Null

$menuClear = New-Object System.Windows.Forms.ToolStripMenuItem("Gunlugu Temizle")
$menuClear.ForeColor = $TextPrimary
$menuClear.Add_Click({ $script:LogBox.Clear() })
$menuActions.DropDownItems.Add($menuClear) | Out-Null

# -- Yardim --
$menuHelp = New-Object System.Windows.Forms.ToolStripMenuItem("Yardim")
$menuHelp.ForeColor = $TextPrimary

$menuAbout = New-Object System.Windows.Forms.ToolStripMenuItem("Hakkinda")
$menuAbout.ForeColor = $TextPrimary
$menuAbout.Add_Click({
        [System.Windows.Forms.MessageBox]::Show(
            "AutoFolder v1.0`n`nDosyalarinizi otomatik olarak uygun klasorlere duzenler.`nHicbir ek program gerektirmez.`n`ngithub.com",
            "Hakkinda",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
    })
$menuHelp.DropDownItems.Add($menuAbout) | Out-Null

$menuStrip.Items.AddRange(@($menuFile, $menuActions, $menuHelp))
$form.MainMenuStrip = $menuStrip
$form.Controls.Add($menuStrip)
# endregion

# region ===== HEADER PANEL =====
$headerPanel = New-Object System.Windows.Forms.Panel
$headerPanel.Location = New-Object System.Drawing.Point(0, 28)
$headerPanel.Size = New-Object System.Drawing.Size(740, 80)
$headerPanel.BackColor = $BgSecondary

$headerPanel.Add_Paint({
        param($s, $e)
        $rect = New-Object System.Drawing.Rectangle(0, 0, $s.Width, $s.Height)
        $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            $rect, $BgSecondary, $BgTertiary,
            [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal
        )
        $e.Graphics.FillRectangle($brush, $rect)
        $brush.Dispose()
        # Alt cizgi
        $pen = New-Object System.Drawing.Pen($Accent, 2)
        $e.Graphics.DrawLine($pen, 0, ($s.Height - 1), $s.Width, ($s.Height - 1))
        $pen.Dispose()
    })

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "AutoFolder"
$lblTitle.Font = $FontTitle
$lblTitle.ForeColor = $TextPrimary
$lblTitle.BackColor = [System.Drawing.Color]::Transparent
$lblTitle.Location = New-Object System.Drawing.Point(24, 12)
$lblTitle.AutoSize = $true
$headerPanel.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "Dosyalarinizi otomatik olarak uygun klasorlere duzenleyin"
$lblSub.Font = $FontSubtitle
$lblSub.ForeColor = $TextSecondary
$lblSub.BackColor = [System.Drawing.Color]::Transparent
$lblSub.Location = New-Object System.Drawing.Point(26, 50)
$lblSub.AutoSize = $true
$headerPanel.Controls.Add($lblSub)

$form.Controls.Add($headerPanel)
# endregion

# region ===== KAYNAK KLASOR =====
$srcPanel = New-Object System.Windows.Forms.Panel
$srcPanel.Location = New-Object System.Drawing.Point(20, 118)
$srcPanel.Size = New-Object System.Drawing.Size(694, 50)
$srcPanel.BackColor = $BgSecondary

$lblSrcTitle = New-Object System.Windows.Forms.Label
$lblSrcTitle.Text = "Kaynak Klasor:"
$lblSrcTitle.Font = $FontBold
$lblSrcTitle.ForeColor = $TextSecondary
$lblSrcTitle.Location = New-Object System.Drawing.Point(12, 6)
$lblSrcTitle.AutoSize = $true
$srcPanel.Controls.Add($lblSrcTitle)

$script:LblSrcPath = New-Object System.Windows.Forms.Label
$script:LblSrcPath.Text = $script:SourceFolder
$script:LblSrcPath.Font = $FontNormal
$script:LblSrcPath.ForeColor = $TextPrimary
$script:LblSrcPath.Location = New-Object System.Drawing.Point(12, 26)
$script:LblSrcPath.Size = New-Object System.Drawing.Size(560, 20)
$srcPanel.Controls.Add($script:LblSrcPath)

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = "Degistir"
$btnBrowse.Font = $FontSmall
$btnBrowse.ForeColor = $TextPrimary
$btnBrowse.BackColor = $BgTertiary
$btnBrowse.FlatStyle = 'Flat'
$btnBrowse.FlatAppearance.BorderColor = $Border
$btnBrowse.FlatAppearance.MouseOverBackColor = $Accent
$btnBrowse.Size = New-Object System.Drawing.Size(100, 34)
$btnBrowse.Location = New-Object System.Drawing.Point(582, 8)
$btnBrowse.Cursor = [System.Windows.Forms.Cursors]::Hand
$btnBrowse.Add_Click({
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = "Kaynak klasoru secin"
        $dlg.SelectedPath = $script:SourceFolder
        if ($dlg.ShowDialog() -eq 'OK') {
            $script:SourceFolder = $dlg.SelectedPath
            $script:LblSrcPath.Text = $dlg.SelectedPath
            Write-Log "Kaynak klasor degistirildi: $($dlg.SelectedPath)" "Info"
        }
    })
$srcPanel.Controls.Add($btnBrowse)
$form.Controls.Add($srcPanel)
# endregion

# region ===== KATEGORI PANELI =====
$catPanel = New-Object System.Windows.Forms.Panel
$catPanel.Location = New-Object System.Drawing.Point(20, 178)
$catPanel.Size = New-Object System.Drawing.Size(694, 195)
$catPanel.BackColor = $BgSecondary

$lblCatTitle = New-Object System.Windows.Forms.Label
$lblCatTitle.Text = "Kategori Eslestirmeleri"
$lblCatTitle.Font = $FontBold
$lblCatTitle.ForeColor = $TextSecondary
$lblCatTitle.Location = New-Object System.Drawing.Point(12, 8)
$lblCatTitle.AutoSize = $true
$catPanel.Controls.Add($lblCatTitle)

$yPos = 32
$catColors = @($Accent, $Success, [System.Drawing.Color]::FromArgb(236, 72, 153),
    [System.Drawing.Color]::FromArgb(14, 165, 233), $Warning,
    [System.Drawing.Color]::FromArgb(168, 85, 247))
$catIcons = @("DOC", "XLS", "IMG", "SND", "VID", "ZIP")
$idx = 0

foreach ($cat in $script:Categories.GetEnumerator()) {
    $catColor = $catColors[$idx % $catColors.Count]
    $catIcon = $catIcons[$idx % $catIcons.Count]

    # Renkli sol cubuk
    $bar = New-Object System.Windows.Forms.Panel
    $bar.Location = New-Object System.Drawing.Point(12, $yPos)
    $bar.Size = New-Object System.Drawing.Size(4, 22)
    $bar.BackColor = $catColor
    $catPanel.Controls.Add($bar)

    # Kategori ismi
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $cat.Key
    $lbl.Font = $FontNormal
    $lbl.ForeColor = $TextPrimary
    $lbl.Location = New-Object System.Drawing.Point(24, $yPos)
    $lbl.AutoSize = $true
    $catPanel.Controls.Add($lbl)

    # Ok isareti
    $arrow = New-Object System.Windows.Forms.Label
    $arrow.Text = "->"
    $arrow.Font = $FontNormal
    $arrow.ForeColor = $TextSecondary
    $arrow.Location = New-Object System.Drawing.Point(200, $yPos)
    $arrow.AutoSize = $true
    $catPanel.Controls.Add($arrow)

    # Hedef klasor
    $target = New-Object System.Windows.Forms.Label
    $target.Text = $cat.Value.Label
    $target.Font = $FontNormal
    $target.ForeColor = $catColor
    $target.Location = New-Object System.Drawing.Point(230, $yPos)
    $target.AutoSize = $true
    $catPanel.Controls.Add($target)

    # Uzantilar
    $exts = New-Object System.Windows.Forms.Label
    $exts.Text = ($cat.Value.Extensions[0..4] -join ", ") + $(if ($cat.Value.Extensions.Count -gt 5) { " ..." } else { "" })
    $exts.Font = $FontSmall
    $exts.ForeColor = $TextSecondary
    $exts.Location = New-Object System.Drawing.Point(380, ($yPos + 1))
    $exts.AutoSize = $true
    $catPanel.Controls.Add($exts)

    $yPos += 26
    $idx++
}

$form.Controls.Add($catPanel)
# endregion

# region ===== DUZENLE BUTONU =====
$btnOrganize = New-Object System.Windows.Forms.Button
$btnOrganize.Text = "DUZENLE"
$btnOrganize.Font = $FontBtn
$btnOrganize.ForeColor = [System.Drawing.Color]::White
$btnOrganize.BackColor = $Accent
$btnOrganize.FlatStyle = 'Flat'
$btnOrganize.FlatAppearance.BorderSize = 0
$btnOrganize.FlatAppearance.MouseOverBackColor = $AccentHover
$btnOrganize.FlatAppearance.MouseDownBackColor = $AccentDark
$btnOrganize.Size = New-Object System.Drawing.Size(694, 48)
$btnOrganize.Location = New-Object System.Drawing.Point(20, 383)
$btnOrganize.Cursor = [System.Windows.Forms.Cursors]::Hand
$btnOrganize.Add_Click({ Start-Organize })
$form.Controls.Add($btnOrganize)
# endregion

# region ===== LOG PANELI =====
$logPanel = New-Object System.Windows.Forms.Panel
$logPanel.Location = New-Object System.Drawing.Point(20, 441)
$logPanel.Size = New-Object System.Drawing.Size(694, 190)
$logPanel.BackColor = $BgSecondary

$lblLogTitle = New-Object System.Windows.Forms.Label
$lblLogTitle.Text = "Islem Gunlugu"
$lblLogTitle.Font = $FontBold
$lblLogTitle.ForeColor = $TextSecondary
$lblLogTitle.Location = New-Object System.Drawing.Point(12, 8)
$lblLogTitle.AutoSize = $true
$logPanel.Controls.Add($lblLogTitle)

$script:LogBox = New-Object System.Windows.Forms.RichTextBox
$script:LogBox.Location = New-Object System.Drawing.Point(8, 30)
$script:LogBox.Size = New-Object System.Drawing.Size(678, 152)
$script:LogBox.BackColor = $BgPrimary
$script:LogBox.ForeColor = $TextSecondary
$script:LogBox.Font = $FontLog
$script:LogBox.BorderStyle = 'None'
$script:LogBox.ReadOnly = $true
$script:LogBox.ScrollBars = 'Vertical'
$logPanel.Controls.Add($script:LogBox)

$form.Controls.Add($logPanel)
# endregion

# region ===== DURUM CUBUGU =====
$statusBar = New-Object System.Windows.Forms.Panel
$statusBar.Dock = 'Bottom'
$statusBar.Height = 30
$statusBar.BackColor = $BgSecondary

$script:StatusLabel = New-Object System.Windows.Forms.Label
$script:StatusLabel.Text = "Hazir"
$script:StatusLabel.Font = $FontSmall
$script:StatusLabel.ForeColor = $TextSecondary
$script:StatusLabel.Location = New-Object System.Drawing.Point(12, 7)
$script:StatusLabel.AutoSize = $true
$statusBar.Controls.Add($script:StatusLabel)

$lblVersion = New-Object System.Windows.Forms.Label
$lblVersion.Text = "v1.0"
$lblVersion.Font = $FontSmall
$lblVersion.ForeColor = $TextSecondary
$lblVersion.Location = New-Object System.Drawing.Point(660, 7)
$lblVersion.AutoSize = $true
$statusBar.Controls.Add($lblVersion)

$form.Controls.Add($statusBar)
# endregion

# Baslangic mesaji
Write-Log "AutoFolder baslatildi. Dosyalarinizi duzenlemek icin 'DUZENLE' butonuna basin veya menu > Islemler > Duzenle secenegini kullanin." "Info"

# Uygulamayi calistir
[System.Windows.Forms.Application]::Run($form)
