# 워프레임 메모리에서 수신 채팅(IRC PRIVMSG) 원문만 찾는다. 읽기 전용 (쓰기 권한 요청 안 함).
param([switch]$Watch, [string]$Lang = 'ko', [switch]$Status)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

Add-Type -TypeDefinition @'
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Runtime.InteropServices;
using System.Text;

public static class ChatScan {
    [StructLayout(LayoutKind.Sequential)]
    struct MBI { public IntPtr Base, AllocBase; public uint AllocProtect, Align1; public IntPtr Size; public uint State, Protect, Type, Align2; }
    [DllImport("kernel32.dll", SetLastError=true)] static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    [DllImport("kernel32.dll")] static extern IntPtr VirtualQueryEx(IntPtr h, IntPtr addr, out MBI mbi, IntPtr len);
    [DllImport("kernel32.dll")] static extern bool ReadProcessMemory(IntPtr h, IntPtr addr, byte[] buf, IntPtr size, out IntPtr read);

    // 채팅이 발견된 작은 구간(최대 약 1MB). 빠른 스캔은 이 구간만 읽는다.
    static readonly ConcurrentDictionary<long, int> hot = new ConcurrentDictionary<long, int>();
    const int Window = 1 << 20;
    static readonly byte[] Key = Encoding.ASCII.GetBytes(" PRIVMSG ");   // #채널(일반 채팅)과 닉네임(귓속말) 둘 다

    static IntPtr Open(int pid) {
        // PROCESS_QUERY_INFORMATION | PROCESS_VM_READ
        IntPtr h = OpenProcess(0x0410, false, pid);
        if (h == IntPtr.Zero) throw new Exception("OpenProcess failed: " + Marshal.GetLastWin32Error());
        return h;
    }

    public static Task<List<string>> StartScan(int pid) { return Task.Factory.StartNew(() => Scan(pid)); }

    public static List<string> Scan(int pid) {
        IntPtr h = Open(pid);
        var found = new List<string>();
        var seen = new HashSet<string>();
        byte[] buf = new byte[4 * Window];
        try {
            long addr = 0; MBI m;
            while (VirtualQueryEx(h, (IntPtr)addr, out m, (IntPtr)Marshal.SizeOf(typeof(MBI))) != IntPtr.Zero) {
                long start = m.Base.ToInt64(), size = m.Size.ToInt64();
                // committed, private/mapped, read-write
                if (m.State == 0x1000 && m.Protect == 0x04) {
                    for (long off = 0; off < size; off += buf.Length - 2048) {
                        IntPtr got;
                        long want = Math.Min(buf.Length, size - off);
                        if (!ReadProcessMemory(h, (IntPtr)(start + off), buf, (IntPtr)want, out got)) continue;
                        foreach (int i in Find(buf, (int)got.ToInt64(), found, seen)) {
                            long at = off + i;
                            long from = Math.Max(0, at / Window * Window - 2048);
                            hot[start + from] = (int)Math.Min(size - from, Window + 4096);
                        }
                    }
                }
                addr = start + size;
            }
        } finally { CloseHandle(h); }
        return found;
    }

    public static List<string> ScanHot(int pid) {
        IntPtr h = Open(pid);
        var found = new List<string>();
        var seen = new HashSet<string>();
        byte[] buf = new byte[Window + 4096];
        try {
            foreach (var w in hot) {
                IntPtr got; int len;
                if (ReadProcessMemory(h, (IntPtr)w.Key, buf, (IntPtr)w.Value, out got)) Find(buf, (int)got.ToInt64(), found, seen);
                else hot.TryRemove(w.Key, out len);
            }
        } finally { CloseHandle(h); }
        return found;
    }

    public static int HotCount { get { return hot.Count; } }

    static List<int> Find(byte[] b, int n, List<string> found, HashSet<string> seen) {
        var hits = new List<int>();
        for (int i = 0; i + Key.Length < n; i++) {
            if (b[i] != Key[0]) continue;
            int k = 1;
            while (k < Key.Length && b[i + k] == Key[k]) k++;
            if (k < Key.Length) continue;
            int s = i; while (s > 0 && i - s < 200 && b[s - 1] >= 0x20) s--;
            int e = i + Key.Length; while (e < n && e - i < 800 && b[e] >= 0x20) e++;
            string line = Encoding.UTF8.GetString(b, s, e - s);
            // 완성된 채팅 줄만 그 구간을 기억한다 (코드 속 문자열 제외)
            if (line.IndexOf('!') >= 0) hits.Add(i);
            if (seen.Add(line)) found.Add(line);
        }
        return hits;
    }
}
'@

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 약어 사전: 함께 배포하는 glossary.txt 다음에 사용자 파일을 읽어 덮어쓴다
function Read-Glossary([string[]]$paths) {
    $map = @{}
    foreach ($path in $paths) {
        if (-not (Test-Path $path)) { continue }
        foreach ($line in Get-Content $path -Encoding UTF8) {
            $f = $line.Split('|')
            if ($f.Count -eq 3 -and -not $line.StartsWith('#')) { $map[$f[0].Trim()] = @($f[1].Trim(), $f[2].Trim()) }
        }
    }
    $map
}
$glossary = Read-Glossary (Join-Path $PSScriptRoot 'glossary.txt'), (Join-Path $env:LOCALAPPDATA 'Babylon\glossary.txt')

# 한글·한자·가나·키릴 문자가 있거나 영문자가 3자 이상 이어지면 $Lang으로 번역. 이미 그 언어면 생략. 닉네임은 보내지 않고 내용만 보낸다.
# 약어는 사전으로 먼저 푼다: 약어만 있는 말은 Google 없이 답하고, 섞인 말은 영어로 풀어서 보낸다.
function Get-Translation([string]$text) {
    if ($Lang -eq 'ko' -and $text -match '[가-힣]') { return $null }
    $word = "(?<![A-Za-z0-9'])[A-Za-z0-9]+(?![A-Za-z0-9'])"
    $words = @([regex]::Matches($text, $word) | ForEach-Object { $_.Value })
    $known = @($words | Where-Object { $glossary.ContainsKey($_) })
    if ($known.Count) {
        $onlyAbbr = $known.Count -eq $words.Count -and [regex]::Replace($text, $word, '') -notmatch '\p{L}'
        if ($onlyAbbr -and $Lang -in 'ko', 'en') {
            $i = [int]($Lang -eq 'ko')
            return (($words | ForEach-Object { $glossary[$_][$i] }) -join ', ')
        }
        $text = [regex]::Replace($text, $word, [Text.RegularExpressions.MatchEvaluator]{ param($m) if ($glossary.ContainsKey($m.Value)) { $glossary[$m.Value][0] } else { $m.Value } })
    }
    if ($text -notmatch '[가-힣\u3040-\u30ff\u4e00-\u9fff\u0400-\u04ff]|[A-Za-z]{3}') { return $null }
    try {
        $url = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=' + $Lang + '&dt=t&q=' + [Uri]::EscapeDataString($text)
        $wc = New-Object Net.WebClient
        $wc.Encoding = [Text.Encoding]::UTF8
        $json = $wc.DownloadString($url) | ConvertFrom-Json
        if ($json[2] -eq $Lang) { return $null }   # 원문 언어가 이미 고른 언어
        return (($json[0] | ForEach-Object { $_[0] }) -join '')
    } catch {
        try { Add-Content (Join-Path $env:LOCALAPPDATA 'Babylon\error.log') "$(Get-Date -Format s) translate failed: $($_.Exception.Message)" -Encoding UTF8 } catch {}
        return $(if ($Lang -eq 'ko') { '(번역 실패)' } else { '(translation failed)' })
    }
}

$p = Get-Process Warframe.x64 | Select-Object -First 1
$shown = New-Object 'System.Collections.Generic.HashSet[string]'

function Show-Chat($lines, [string]$source) {
    foreach ($raw in $lines) {
        # ":닉!계정@호스트 PRIVMSG 대상 :내용" -> "닉: 내용" (계정·호스트는 출력하지 않음)
        if ($raw -match '([^\s:!]+)!\S* PRIVMSG (\S+) :(.*)$') {
            # switch -Regex가 $Matches를 덮어쓰므로 먼저 옮겨 둔다
            $nick = $Matches[1]; $target = $Matches[2]; $text = $Matches[3]
            # 대상이 #채널이 아니면 귓속말. 채널은 이름 앞글자로 탭을 나눈다 (S=분대, H_=지역, C/A=클랜·동맹, Q_/R_/T_=질문·모집·거래)
            $tab = switch -CaseSensitive -Regex ($target) {
                '^[^#]'          { '귓속말'; break }
                '^#S[0-9a-f]+'   { '분대'; break }
                '^#H_'           { '지역'; break }
                '^#[CA][0-9a-f]+' { '클랜'; break }
                '^#Q_'           { '질문'; break }
                '^#R_'           { '모집'; break }
                '^#T_'           { '거래'; break }
                default          { '기타' }
            }
            # 한국어가 아니면 말머리를 영어로 (overlay.ps1의 탭 이름과 같아야 한다)
            if ($Lang -ne 'ko') { $tab = @{ '귓속말' = 'Whisper'; '분대' = 'Squad'; '지역' = 'Region'; '클랜' = 'Clan'; '질문' = 'Q&A'; '모집' = 'Recruit'; '거래' = 'Trade'; '기타' = 'Other' }[$tab] }
            # 닉네임 앞의 ` 와 뒤의 플랫폼 아이콘 글자(사용자 정의 영역)는 지운다
            $msg = "[$tab] $($nick -replace '[`\uE000-\uF8FF]', ''): $text"
            if ($shown.Add($msg)) {
                $msg
                if ($source -in 'hot','full') { Add-Content $stats "$(Get-Date -Format s) $source hot-windows=$([ChatScan]::HotCount)" }
                $ko = Get-Translation $text
                if ($ko) { "    → $ko" }
            }
        }
    }
}

if (-not $Watch) { Show-Chat ([ChatScan]::Scan($p.Id)) 'once'; return }

Write-Host $(if ($Lang -eq 'ko') { '채팅 감시 중 (끝내기: Ctrl+C)' } else { 'Watching chat (Ctrl+C to stop)' })
$dataDir = Join-Path $env:LOCALAPPDATA 'Babylon'
[void](New-Item -ItemType Directory -Force $dataDir)
$stats = Join-Path $dataDir 'scan-stats.log'   # 새 채팅을 어느 스캔이 먼저 찾았는지 (내용은 안 남김)
$full = [ChatScan]::StartScan($p.Id)
$doneAt = $null
$first = $true
while (-not $p.HasExited) {
    Show-Chat ([ChatScan]::ScanHot($p.Id)) $(if ($first) { '' } else { 'hot' })
    if ($full.IsCompleted) {
        if (-not $doneAt) {
            Show-Chat $full.Result $(if ($first) { '' } else { 'full' })
            $first = $false
            if ($Status) { '#scan' }
            $doneAt = Get-Date
        } elseif (((Get-Date) - $doneAt).TotalSeconds -ge 2) {
            $full = [ChatScan]::StartScan($p.Id)
            $doneAt = $null
        }
    }
    Start-Sleep -Milliseconds 1000
}
