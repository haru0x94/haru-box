# Babylon — third-party Warframe add-on / 워프레임 서드파티 애드온

[**English**](#english) · [**한국어**](#한국어) · [**Download**](https://github.com/haru0x94/haru-box/releases/latest)

> Babylon is an unofficial third-party add-on. It is not made, endorsed, or supported by Digital Extremes.
> Babylon은 비공식 서드파티 애드온이며 Digital Extremes와 관련이 없습니다.

## English

**A chat translation overlay for Warframe. It translates Chinese chat that the game only shows as `****`.**

Players whose client language differs see each other's chat as `***`. Babylon shows the original text and a translation. If you play on an English client (for AlecaFrame or other reasons), you can read the Korean chat too.

**In game**

![Chat shown as asterisks in game](docs/ingame.png)

**Babylon** — original and translation

![Babylon showing original and translation](docs/translated.png)

**Korean chat that an English client shows as `*****`**

![English client showing asterisks](docs/en-ingame.png)

![Babylon showing the Korean text](docs/en-translated.png)

**Whispers and trade messages** are translated too, and the overlay lets you notice trade whispers while doing something else.

![Whisper translation example](docs/screenshot.png)

(Nicknames and links are hidden.)

### Install

Download `BabylonSetup.exe` from the [latest release](https://github.com/haru0x94/haru-box/releases/latest).

1. Run the installer (administrator rights). If Windows SmartScreen appears, choose `More info > Run anyway`.
2. Start Warframe, run `Babylon`, and pick your language. Drag the window to move it. Lock its position from the tray icon to let clicks pass through.

### Features

- 10 target languages; English UI for non-Korean
- No API key, login, or fee
- Tabs per channel, 200 messages per tab, mouse wheel to scroll back (when not locked)
- Warframe abbreviation glossary (`tyvm`, `wts`, `lf` …)

### Troubleshooting

Right-click the tray icon > `Open error log`, or send `%LOCALAPPDATA%\Babylon\error.log` (chat text is not logged).

### Warning

- It only **reads** game memory and never changes it. It may still be considered against the terms of service and your account could be banned. Use at your own risk.
- Chat and whisper text (without nicknames) is sent to Google Translate.
- Whisper and clan tab messages are saved on your PC in `%LOCALAPPDATA%\Babylon\history.json`. Delete them from the tray menu.
- It uses an unofficial Google Translate endpoint, which may stop working at any time.
- Tested only on the author's PC.

## 한국어

**워프레임 채팅 번역 오버레이입니다. 게임에서 `****`로만 보이는 중국어 채팅도 원문을 읽어 번역합니다.**

아시아 서버에서 중국인을 자주 만나는데, 채팅이 `***`로만 보여 뭐라는지 궁금할 때가 있습니다. Babylon은 그 채팅을 원문과 번역으로 보여 줍니다. 알레카프레임 등의 이유로 영어 클라이언트를 쓰면서 한국어를 못 읽던 문제도 해결됩니다. 화면 예시는 위 영어 설명에 있습니다.

### 설치

[최신 릴리스](https://github.com/haru0x94/haru-box/releases/latest)에서 `BabylonSetup.exe`를 받습니다.

1. 설치합니다(관리자 권한 필요). "Windows의 PC 보호" 창이 뜨면 `추가 정보 > 실행`.
2. 워프레임을 켠 뒤 `Babylon`을 실행하고 번역 언어를 고릅니다. 창은 끌어서 옮기고, 트레이 아이콘에서 위치를 고정하면 클릭이 통과합니다.

### 기능

- 번역 언어 10개, 한국어가 아니면 화면은 영어
- API 키·로그인·요금 없음
- 채널별 탭, 탭마다 200건 보관, 마우스 휠로 지난 채팅 보기(위치 고정을 끈 상태)
- 귓속말·거래 문의 번역, 다른 일을 하면서도 거래 귓속말 확인
- 워프레임 약어 사전 (`tyvm`, `wts`, `lf` …)

### 안 될 때

트레이의 탑 아이콘 > `오류 로그 열기`, 또는 `%LOCALAPPDATA%\Babylon\error.log` 내용을 알려 주세요(채팅 내용은 기록하지 않습니다).

### 주의

- 게임 메모리를 **읽기만** 하고 바꾸지 않습니다. 그래도 약관 위반으로 보아 계정이 정지될 수 있으며, 책임은 사용자에게 있습니다.
- 채팅·귓속말 내용(닉네임 제외)은 번역을 위해 Google로 전송됩니다.
- 귓속말·클랜 탭 채팅은 이 PC의 `%LOCALAPPDATA%\Babylon\history.json`에 저장합니다. 트레이의 `저장된 채팅 기록 지우기`로 삭제합니다.
- 구글의 비공식 번역 주소를 써서 언제든 막힐 수 있습니다.
- 만든 사람의 PC에서만 시험했습니다.
