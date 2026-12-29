# Babylon — 워프레임 채팅 번역 오버레이 / Warframe chat translation overlay

아시아 서버에서 중국인을 자주 만나는데, 채팅이 `***`로만 보여 뭐라는지 궁금할 때가 있습니다. Babylon은 그 채팅을 원문과 번역으로 보여 줍니다. 알레카프레임 등의 이유로 영어 클라이언트를 쓰면서 한국어를 못 읽던 문제도 해결됩니다.
Players whose client language differs see each other's chat as `***`. Babylon shows the original text and a translation.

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

귓속말과 거래 문의도 번역합니다. 오버레이라서 다른 게임을 켜 놓고도 거래 귓속말이 온 것을 볼 수 있습니다.
Whispers and trade messages are translated too, and the overlay lets you notice trade whispers while doing something else.

![귓속말 번역 예시](docs/screenshot.png)

(닉네임은 가렸습니다. / Nicknames are hidden.)

## 다운로드 / Download

[**최신 버전 / Latest release**](https://github.com/haru0x94/haru-box/releases/latest) → `BabylonSetup.exe`

1. 설치합니다(관리자 권한 필요). "Windows의 PC 보호" 창이 뜨면 `추가 정보 > 실행`.
   Run the installer (admin rights). If Windows SmartScreen appears, choose `More info > Run anyway`.
2. 워프레임을 켠 뒤 `Babylon`을 실행하고 번역 언어를 고릅니다. 창은 끌어서 옮기고, 트레이 아이콘에서 위치를 고정하면 클릭이 통과합니다.
   Start Warframe, run `Babylon`, and pick your language.

## 기능 / Features

- 번역 언어 10개, 한국어가 아니면 화면은 영어 / 10 target languages, English UI for non-Korean
- API 키·로그인·요금 없음 / No API key, login, or fee
- 채널별 탭: 귓속말·분대·지역·클랜·거래 등 / Tabs per channel
- 탭마다 최근 200건 보관, 마우스 휠로 지난 채팅 보기(위치 고정을 끈 상태) / 200 messages per tab, mouse wheel to scroll back (when not locked)
- 워프레임 약어 사전 (`tyvm`, `wts`, `lf` …) / Warframe abbreviation glossary
- 게임 위에 뜨는 반투명 창, 위치 고정(클릭 통과) / Always-on-top overlay with click-through lock

- 귓속말·클랜 채팅은 다시 켜도 보이도록 이 PC의 `%LOCALAPPDATA%\Babylon\history.json`에 저장합니다. 트레이의 `저장된 채팅 기록 지우기`로 삭제합니다.
  Whisper and clan messages are saved on your PC in that file; delete them from the tray menu.

## 안 될 때 / Troubleshooting

트레이의 탑 아이콘 > `오류 로그 열기`, 또는 `%LOCALAPPDATA%\Babylon\error.log` 내용을 알려 주세요(채팅 내용은 기록하지 않습니다).
Right-click the tray icon > `Open error log`, or send `%LOCALAPPDATA%\Babylon\error.log` (chat text is not logged).

## 주의 / Warning

- 게임 메모리를 **읽기만** 하고 바꾸지 않습니다. 그래도 약관 위반으로 보아 계정이 정지될 수 있으며, 책임은 사용자에게 있습니다.
  It only **reads** game memory. It may still be considered against the terms of service and your account could be banned. Use at your own risk.
- 채팅·귓속말 내용(닉네임 제외)은 번역을 위해 Google로 전송됩니다.
  Chat and whisper text (without nicknames) is sent to Google Translate.
- 구글의 비공식 번역 주소를 써서 언제든 막힐 수 있습니다.
  It uses an unofficial Google Translate endpoint, which may stop working at any time.
- 만든 사람의 PC에서만 시험했습니다. 안 되면 위의 오류 로그와 함께 알려 주세요.
  Tested only on the author's PC.
