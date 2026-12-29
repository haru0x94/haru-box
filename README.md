# Babylon — 워프레임 채팅 번역 오버레이 / Warframe chat translation overlay

**게임에서 `****`로만 보이는 중국어 채팅도 원문을 읽어 번역합니다.**
**Translates Chinese chat that the game only shows as `****`.**

**게임 채팅 / In game**

![게임에서는 별표로 보임](docs/ingame.png)

**Babylon** — 원문과 번역 / original and translation

![원문과 번역이 보임](docs/translated.png)

**영어 클라이언트에서 `*****`로 보이는 한국어도 읽을 수 있습니다.**
**Korean chat that an English client shows as `*****` is readable too.**

**게임 채팅 / In game (English client)**

![영어 클라에서는 별표로 보임](docs/en-ingame.png)

**Babylon**

![한국어 원문이 보임](docs/en-translated.png)

귓속말과 거래 문의도 번역합니다. / Whispers and trade messages are translated too.

![귓속말 번역 예시](docs/screenshot.png)

(닉네임은 가렸습니다. / Nicknames are hidden.)

## 다운로드 / Download

[**최신 버전 / Latest release**](https://github.com/haru0x94/haru-box/releases/latest) → `BabylonSetup.exe`

1. 설치합니다(관리자 권한 필요). "Windows의 PC 보호" 창이 뜨면 `추가 정보 > 실행`.
   Run the installer (admin rights). If Windows SmartScreen appears, choose `More info > Run anyway`.
2. 워프레임을 켠 뒤 `Babylon`을 실행하고 번역 언어를 고릅니다.
   Start Warframe, run `Babylon`, and pick your language.

## 기능 / Features

- 번역 언어 10개 / 10 target languages
- 채널별 탭: 귓속말·분대·지역·클랜·거래 등 / Tabs per channel
- 워프레임 약어 사전 (`tyvm`, `wts`, `lf` …) / Warframe abbreviation glossary
- 게임 위에 뜨는 반투명 창, 위치 고정(클릭 통과) / Always-on-top overlay with click-through lock

## 안 될 때 / Troubleshooting

트레이의 탑 아이콘 > `오류 로그 열기`, 또는 `%LOCALAPPDATA%\Babylon\error.log` 내용을 알려 주세요(채팅 내용은 기록하지 않습니다).
Right-click the tray icon > `Open error log`, or send `%LOCALAPPDATA%\Babylon\error.log` (chat text is not logged).

## 주의 / Warning

- 게임 메모리를 **읽기만** 하고 바꾸지 않습니다. 그래도 약관 위반으로 보아 계정이 정지될 수 있으며, 책임은 사용자에게 있습니다.
  It only **reads** game memory. It may still be considered against the terms of service and your account could be banned. Use at your own risk.
- 채팅·귓속말 내용(닉네임 제외)은 번역을 위해 Google로 전송됩니다.
  Chat and whisper text (without nicknames) is sent to Google Translate.
