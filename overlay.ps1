# scan.ps1 -Watch 결과를 게임 위에 띄운다. 트레이 아이콘에서 위치 고정(클릭 통과)·종료.
param([string]$Shot)   # 시험용: 지정하면 15초 뒤 오버레이를 PNG로 저장하고 종료
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms, System.Drawing

# 문제를 알 수 있게 오류를 파일에 남긴다 (채팅 내용은 남기지 않음)
$logDir = Join-Path $env:LOCALAPPDATA 'Babylon'
[void](New-Item -ItemType Directory -Force $logDir)
$logFile = Join-Path $logDir 'error.log'
if ((Test-Path $logFile) -and (Get-Item $logFile).Length -gt 1MB) { Remove-Item $logFile }
function Write-Log([string]$text) { try { Add-Content $logFile "$(Get-Date -Format s) $text" -Encoding UTF8 } catch {} }
$savedLang = "$(Get-Content (Join-Path $logDir 'overlay-lang.txt') -TotalCount 1 -ErrorAction SilentlyContinue)".Trim()
$uiKo = if ($savedLang) { $savedLang -eq 'ko' } else { 'ko' -in [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName, [Globalization.CultureInfo]::CurrentCulture.TwoLetterISOLanguageName }
function Show-Box([string]$korean, [string]$english) {
    if (-not $Shot) { [void][Windows.MessageBox]::Show($(if ($uiKo) { $korean } else { $english }), 'Babylon') }
}
trap {
    Write-Log "fatal: $($_.Exception.Message) | $($_.ScriptStackTrace -replace '\r?\n', ' / ')"
    Show-Box "실행하지 못했습니다.`n$($_.Exception.Message)`n`n오류 기록: $logFile" "Babylon could not start.`n$($_.Exception.Message)`n`nLog: $logFile"
    exit 1
}
$versionFile = Join-Path $PSScriptRoot 'VERSION'
$version = if (Test-Path $versionFile) { "$(Get-Content $versionFile -TotalCount 1)".Trim() } else { '?' }
Write-Log "start version=$version windows=$([Environment]::OSVersion.Version) ps=$($PSVersionTable.PSVersion) ui=$([Globalization.CultureInfo]::CurrentUICulture.Name)"

$mutex = New-Object Threading.Mutex($false, 'babylon-overlay')
if (-not $mutex.WaitOne(0)) {
    Write-Log 'already running'
    Show-Box 'Babylon이 이미 실행 중입니다. 작업 표시줄 오른쪽의 탑 아이콘을 확인하세요.' 'Babylon is already running. Look for the tower icon in the system tray.'
    exit
}

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class Win {
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);
}
'@

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Babylon" Width="520" SizeToContent="Height" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" Topmost="True" ShowInTaskbar="False" ShowActivated="False">
  <Border Background="#B0000000" CornerRadius="6" Padding="10">
    <StackPanel>
      <StackPanel x:Name="Tabs" Orientation="Horizontal" Margin="0,0,0,6"/>
      <TextBlock x:Name="Status" Foreground="#AAAAAA" FontSize="12"/>
      <StackPanel x:Name="List"/>
      <TextBlock x:Name="More" Foreground="#87CEEB" FontSize="12" Visibility="Collapsed"/>
    </StackPanel>
  </Border>
</Window>
'@
$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
$list = $win.FindName('List')
$status = $win.FindName('Status')

# 번역 언어 고르기 (마지막 선택을 기억)
$languages = [ordered]@{ '한국어' = 'ko'; 'English' = 'en'; '日本語' = 'ja'; '简体中文' = 'zh-CN'; '繁體中文' = 'zh-TW'; 'Русский' = 'ru'; 'Español' = 'es'; 'Português' = 'pt'; 'Deutsch' = 'de'; 'Français' = 'fr' }
# 설정은 사용자 폴더에 둔다 (Program Files에는 쓸 수 없다)
$dataDir = Join-Path $env:LOCALAPPDATA 'Babylon'
[void](New-Item -ItemType Directory -Force $dataDir)
$langFile = Join-Path $dataDir 'overlay-lang.txt'
$lang = if ([Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'ko') { 'ko' } else { 'en' }
if (Test-Path $langFile) { $saved = "$(Get-Content $langFile -TotalCount 1)".Trim(); if ($saved -in $languages.Values) { $lang = $saved } }
if (-not $Shot) {
    [xml]$pickXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Babylon" Width="360" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterScreen" Topmost="True">
  <StackPanel Margin="16">
    <TextBlock x:Name="Prompt" TextWrapping="Wrap" Margin="0,0,0,8"/>
    <ComboBox x:Name="Lang" FontSize="14"/>
    <Border BorderBrush="#C0392B" BorderThickness="1" CornerRadius="4" Padding="8" Margin="0,12,0,0">
      <StackPanel>
        <TextBlock x:Name="WarnTitle" FontSize="12" FontWeight="Bold" Foreground="#C0392B"/>
        <TextBlock x:Name="WarnBody" TextWrapping="Wrap" FontSize="12"/>
      </StackPanel>
    </Border>
    <CheckBox x:Name="Agree" Margin="0,10,0,0"/>
    <Button x:Name="Start" IsDefault="True" IsEnabled="False" Margin="0,12,0,0" Padding="0,5"/>
  </StackPanel>
</Window>
'@
    $pick = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $pickXaml))
    $combo = $pick.FindName('Lang')
    foreach ($name in $languages.Keys) { [void]$combo.Items.Add($name) }
    # 화면 문구: 번역 언어가 한국어면 한글, 그 외에는 영어
    function Set-PickText {
        $ko = $languages[[string]$combo.SelectedItem] -eq 'ko'
        $pick.FindName('Prompt').Text = if ($ko) { '어느 언어로 번역할까요?' } else { 'Translate chat into which language?' }
        $pick.FindName('WarnTitle').Text = if ($ko) { '주의 사항' } else { 'Warning' }
        $pick.FindName('WarnBody').Text = if ($ko) { @(
            '이 프로그램은 게임 메모리를 읽습니다. 게임 파일과 게임 메모리는 바꾸지 않습니다.'
            'DE는 외부 프로그램을 쓰는 책임이 이용자 본인에게 있다고 밝히고 있습니다. 계정 제재 여부는 DE가 판단하며, 이 프로그램을 써도 제재받지 않는다고 보장하지 않습니다.'
            '사용에 따른 책임은 전적으로 이용자 본인에게 있습니다.'
            '채팅·귓속말 내용(닉네임 제외)은 번역을 위해 Google로 전송됩니다.') -join "`n" }
        else { @(
            'This program reads the game''s memory. It does not modify game files or game memory.'
            'DE states that you use third-party software at your own risk. DE decides on account penalties, and there is no guarantee that using this program will not get you penalized.'
            'You are solely responsible for using it.'
            'Chat and whisper text (without nicknames) is sent to Google for translation.') -join "`n" }
        $pick.FindName('Agree').Content = if ($ko) { '위 내용을 읽었고 동의합니다' } else { 'I have read and agree to the above' }
        $pick.FindName('Start').Content = if ($ko) { '시작' } else { 'Start' }
    }
    $combo.Add_SelectionChanged({ Set-PickText })
    $combo.SelectedIndex = @($languages.Values).IndexOf($lang)
    Set-PickText
    $pick.FindName('Start').Add_Click({ $pick.DialogResult = $true })
    $agree = $pick.FindName('Agree')
    $agree.Add_Click({ $pick.FindName('Start').IsEnabled = [bool]$agree.IsChecked })
    $iconFile = Join-Path $PSScriptRoot 'babylon.ico'
    if (Test-Path $iconFile) { $pick.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile) }
    if (-not $pick.ShowDialog()) { exit }
    $lang = $languages[[string]$combo.SelectedItem]
    Set-Content $langFile $lang -Encoding Ascii
}

# 탭 이름과 화면 문구. 탭 이름은 scan.ps1의 말머리와 같아야 한다
$ko = $lang -eq 'ko'
$tabNames = if ($ko) { '전체', '귓속말', '분대', '지역', '클랜', '질문', '모집', '거래', '기타' }
            else { 'All', 'Whisper', 'Squad', 'Region', 'Clan', 'Q&A', 'Recruit', 'Trade', 'Other' }
$allTab = $tabNames[0]; $otherTab = $tabNames[-1]
$status.Text = if ($ko) { '채팅 번역 대기 중 (끌어서 이동)' } else { 'Waiting for chat (drag to move)' }
$posFile = Join-Path $dataDir 'overlay-pos.json'
$win.Left = 20; $win.Top = 200
if (Test-Path $posFile) { $pos = Get-Content $posFile -Raw | ConvertFrom-Json; $win.Left = $pos.Left; $win.Top = $pos.Top }
$win.Add_MouseLeftButtonDown({ $win.DragMove() })

function Set-ClickThrough([bool]$on) {
    $h = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
    $style = [Win]::GetWindowLong($h, -20) -bor 0x80        # TOOLWINDOW
    if ($on) { $style = $style -bor 0x08000020 }            # NOACTIVATE | TRANSPARENT
    else { $style = $style -band (-bnot 0x08000020) }
    [void][Win]::SetWindowLong($h, -20, $style)
}

$tray = New-Object Windows.Forms.NotifyIcon
$iconFile = Join-Path $PSScriptRoot 'babylon.ico'
$tray.Icon = if (Test-Path $iconFile) { New-Object Drawing.Icon $iconFile, 32, 32 } else { [Drawing.SystemIcons]::Information }
$tray.Text = 'Babylon'
$menu = New-Object Windows.Forms.ContextMenuStrip
$lock = New-Object Windows.Forms.ToolStripMenuItem $(if ($ko) { '위치 고정 (클릭 통과)' } else { 'Lock position (click-through)' })
$lock.CheckOnClick = $true
$lock.Add_CheckedChanged({ Set-ClickThrough $lock.Checked })
$quit = New-Object Windows.Forms.ToolStripMenuItem $(if ($ko) { '종료' } else { 'Exit' })
$quit.Add_Click({ $win.Close() })
$openLog = New-Object Windows.Forms.ToolStripMenuItem $(if ($ko) { '오류 로그 열기' } else { 'Open error log' })
$openLog.Add_Click({ Start-Process notepad.exe "`"$logFile`"" })
[void]$menu.Items.Add($lock); [void]$menu.Items.Add($openLog); [void]$menu.Items.Add($quit)
$tray.ContextMenuStrip = $menu
$tray.Visible = $true

$tabBar = $win.FindName('Tabs')
$script:current = $allTab
$script:lastTab = $otherTab
$unread = @{}
# 탭마다 따로 보관한다 (거래 채팅이 많아도 클랜 채팅이 밀려나지 않게). 탭당 200건
$keep = 200; $page = 8
$history = @{}; foreach ($name in $tabNames) { $history[$name] = New-Object 'System.Collections.Generic.List[object]' }
$script:seq = 0; $script:offset = 0; $script:lastItem = $null; $script:dirty = $false
$more = $win.FindName('More')
# 귓속말·클랜은 껐다 켜도 남도록 이 PC에 저장한다 (다른 탭은 저장하지 않음)
$historyFile = Join-Path $dataDir 'history.json'
$savedTabs = 1, 4
$seen = New-Object 'System.Collections.Generic.HashSet[string]'

function New-Line([string]$text) {
    $t = New-Object Windows.Controls.TextBlock
    $t.Text = $text; $t.TextWrapping = 'Wrap'; $t.FontSize = 15
    if ($text.StartsWith('    ')) { $t.Foreground = [Windows.Media.Brushes]::Gold; $t.Margin = '0,0,0,4' }
    else { $t.Foreground = [Windows.Media.Brushes]::White }
    $t
}

function Get-Items {
    if ($script:current -ne $allTab) { return $history[$script:current].ToArray() }
    $history.Values | ForEach-Object { $_.ToArray() } | Sort-Object Seq
}

function Update-View {
    $list.Children.Clear()
    $items = @(Get-Items)
    $script:offset = [Math]::Max(0, [Math]::Min($script:offset, $items.Count - $page))
    $last = $items.Count - 1 - $script:offset
    if ($last -ge 0) {
        foreach ($item in $items[[Math]::Max(0, $last - $page + 1)..$last]) {
            [void]$list.Children.Add((New-Line $item.Text))
            if ($item.Translation) { [void]$list.Children.Add((New-Line $item.Translation)) }
        }
    }
    $more.Visibility = if ($script:offset) { 'Visible' } else { 'Collapsed' }
    $more.Text = if ($ko) { "▼ 아래에 $($script:offset)건 (휠을 내리면 최신)" } else { "▼ $($script:offset) newer (scroll down)" }
    foreach ($b in $tabBar.Children) {
        $name = [string]$b.Tag
        $b.Child.Text = if ($unread[$name]) { "$name ($($unread[$name]))" } else { $name }
        $b.Background = if ($name -eq $script:current) { [Windows.Media.Brushes]::SteelBlue } else { [Windows.Media.Brushes]::Transparent }
    }
}

function Add-Item([string]$tab, [string]$text, [string]$translation) {
    $item = [pscustomobject]@{ Seq = ++$script:seq; Tab = $tab; Text = $text; Translation = $translation }
    $history[$tab].Add($item)
    if ($history[$tab].Count -gt $keep) { $history[$tab].RemoveAt(0) }
    $item
}

# 번역 줄(들여쓰기)은 바로 앞 채팅에 붙는다
function Add-Line([string]$text) {
    if ($text -match '^\[(.+?)\] (.*)$') {
        $tab = $Matches[1]; $body = $Matches[2]
        if (-not $history.ContainsKey($tab)) { $tab = $otherTab }
        # 저장해 둔 채팅이 메모리에서 다시 잡히면 건너뛴다
        if (-not $seen.Add("$($tabNames.IndexOf($tab))|$body")) { $script:lastItem = $null; return }
        $script:lastItem = Add-Item $tab $text ''
        if ($script:current -ne $allTab -and $script:current -ne $tab) { $unread[$tab]++ }
        elseif ($script:offset) { $script:offset++ }   # 지난 채팅을 보는 중이면 화면을 고정
        if ($tabNames.IndexOf($tab) -in $savedTabs) { $script:dirty = $true }
    }
    elseif ($script:lastItem) {
        $script:lastItem.Translation = $text
        if ($tabNames.IndexOf($script:lastItem.Tab) -in $savedTabs) { $script:dirty = $true }
    }
}

function Save-History {
    if ($Shot -or -not $script:dirty) { return }
    $script:dirty = $false
    try {
        $rows = @(foreach ($i in $savedTabs) {
            foreach ($item in $history[$tabNames[$i]]) {
                @{ Seq = $item.Seq; Tab = $i; Body = $item.Text.Substring($item.Text.IndexOf('] ') + 2); Translation = $item.Translation }
            }
        }) | Sort-Object { $_.Seq }
        ConvertTo-Json -InputObject @($rows) -Compress | Set-Content $historyFile -Encoding UTF8
    } catch { Write-Log "history save failed: $($_.Exception.Message)" }
}

if (Test-Path $historyFile) {
    try {
        $rows = Get-Content $historyFile -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($row in $rows) {
            if ($row.Tab -notin $savedTabs -or -not $seen.Add("$($row.Tab)|$($row.Body)")) { continue }
            $tab = $tabNames[$row.Tab]
            [void](Add-Item $tab "[$tab] $($row.Body)" $row.Translation)
        }
    } catch { Write-Log "history load failed: $($_.Exception.Message)" }
}

# 마우스 휠: 위로 올리면 지난 채팅 (위치 고정 중에는 동작하지 않음)
$win.Add_MouseWheel({
    param($sender, $e)
    $script:offset += [Math]::Sign($e.Delta)
    Update-View
    $e.Handled = $true
})

$clear = New-Object Windows.Forms.ToolStripMenuItem $(if ($ko) { '저장된 채팅 기록 지우기' } else { 'Delete saved chat history' })
$clear.Add_Click({
    foreach ($items in $history.Values) { $items.Clear() }
    $unread.Clear(); $script:offset = 0; $script:lastItem = $null; $script:dirty = $false
    Remove-Item $historyFile -ErrorAction SilentlyContinue
    Update-View
})
$menu.Items.Insert($menu.Items.Count - 1, $clear)

foreach ($name in $tabNames) {
    $b = New-Object Windows.Controls.Border
    $b.Tag = $name; $b.Padding = '7,2,7,2'; $b.CornerRadius = 4; $b.Cursor = 'Hand'
    $label = New-Object Windows.Controls.TextBlock
    $label.Foreground = [Windows.Media.Brushes]::White; $label.FontSize = 13
    $b.Child = $label
    $b.Add_MouseLeftButtonDown({
        param($sender, $e)
        $script:current = [string]$sender.Tag
        $script:offset = 0
        $unread.Remove($script:current)
        if ($script:current -eq $allTab) { $unread.Clear() }
        Update-View
        $e.Handled = $true   # 창 끌기로 넘어가지 않게
    })
    [void]$tabBar.Children.Add($b)
}
Update-View

$worker = [PowerShell]::Create()
[void]$worker.AddCommand((Join-Path $PSScriptRoot 'scan.ps1')).AddParameter('Watch').AddParameter('Lang', $lang).AddParameter('Status')
$in = New-Object 'System.Management.Automation.PSDataCollection[psobject]'
$in.Complete()
$out = New-Object 'System.Management.Automation.PSDataCollection[psobject]'
$job = $worker.BeginInvoke($in, $out)

$started = Get-Date
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(500)
$timer.Add_Tick({
    $new = $out.ReadAll()
    if ($new.Count) {
        $changed = $false
        foreach ($line in $new) {
            if ("$line" -eq '#scan') {
                # 전체 검사가 한 번 끝날 때마다 온다. 이 시각이 바뀌면 정상 동작 중
                $time = Get-Date -Format HH:mm:ss
                $count = ($history.Values | Measure-Object -Property Count -Sum).Sum
                $status.Text = if ($ko) { "감시 중 · 마지막 검사 $time · 채팅 ${count}건" } else { "Watching · last scan $time · $count messages" }
            }
            else { Add-Line "$line"; $changed = $true }
        }
        if ($changed) { Update-View; Save-History }
    }
    if ($job.IsCompleted -and -not $script:stopped) {
        $script:stopped = $true
        $err = if ($worker.Streams.Error.Count) { $worker.Streams.Error[0].ToString() } elseif ($worker.InvocationStateInfo.Reason) { $worker.InvocationStateInfo.Reason.Message } else { '' }
        Write-Log "watch stopped: $err"
        $hint = if (-not (Get-Process Warframe.x64 -ErrorAction SilentlyContinue)) {
                    if ($ko) { '워프레임이 켜져 있지 않습니다. 게임을 켠 뒤 다시 실행하세요.' } else { 'Warframe is not running. Start the game, then run Babylon again.' } }
                elseif ($err -match 'OpenProcess failed') {
                    if ($ko) { '게임 메모리를 열 수 없습니다. Babylon을 관리자 권한으로 실행해 보세요.' } else { 'Cannot open the game process. Try running Babylon as administrator.' } }
                else { if ($ko) { "오류로 멈췄습니다: $err" } else { "Stopped by an error: $err" } }
        $status.Text = if ($ko) { "감시 중지 · $hint (트레이 > 오류 로그 열기)" } else { "Stopped · $hint (tray > Open error log)" }
        $status.TextWrapping = 'Wrap'; $status.Foreground = [Windows.Media.Brushes]::Orange
    }
    if ($Shot -and ((Get-Date) - $started).TotalSeconds -ge 15) {
        $el = $win.Content
        $bmp = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$el.ActualWidth), ([int]$el.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
        $bmp.Render($el)
        $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
        $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
        $fs = [IO.File]::Create($Shot); $enc.Save($fs); $fs.Close()
        $win.Close()
    }
})
$win.Add_Loaded({ Set-ClickThrough $false; $timer.Start() })
$win.Add_Closed({
    $timer.Stop()
    Save-History
    if (-not $Shot) { @{ Left = $win.Left; Top = $win.Top } | ConvertTo-Json | Set-Content $posFile }
    $tray.Visible = $false; $tray.Dispose()
    [void]$worker.BeginStop($null, $null)
})
[void]$win.ShowDialog()
