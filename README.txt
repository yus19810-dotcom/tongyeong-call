통영통합콜 V17.5 - 모바일 대기음악 / 반복 ARS 입력 수정

[이번 버전 변경]
1. 통화 종료 동기화
   - 어느 한쪽이 통화 종료를 누르면 서버가 양쪽에 종료 신호를 보냅니다.
   - 통화 ID의 참여자만 종료 신호를 처리하도록 확인합니다.
2. WebRTC 연결
   - ICE 서버 설정을 서버에서 받아오도록 변경했습니다.
   - STUN 기본값을 유지하고, TURN 환경변수를 설정하면 TURN relay도 사용합니다.
   - 상담원이 받으면 연결 음원을 재생하고 약 3초 후 WebRTC 연결을 시작합니다.
3. ARS 연결
   - 상담원 통화 화면에서 고유번호 / 인증번호를 선택해 ARS를 보낼 수 있습니다.
   - 시민 화면에서 안내 음성 후 번호를 입력합니다.
   - 마지막 입력 후 5초 동안 추가 입력이 없으면 자동 전송합니다.
   - 상담원 화면의 ARS 수신 내용 창에 입력값과 자동전송 여부가 표시됩니다.
4. 통화 녹음
   - 양쪽 모두 녹음에 동의한 경우에만 실제 통화 연결 시점부터 녹음합니다.
   - 양쪽 음성을 브라우저에서 하나의 오디오 파일로 합쳐 서버에 저장합니다.
   - 서버 저장 위치: data/recordings/
5. 대기열
   - 상담원 5명 이상 통화 중 대기 시 업로드한 대기 안내 음원을 먼저 재생하고 대기 음악을 재생합니다.
   - 25초마다 안내 음원과 대기 음악을 반복합니다.
6. 음원
   - 수신 벨소리: 업로드된 수신음(약 2.1초)
   - 연결음: 업로드된 상담원 연결 대기 음원 앞부분(3초)
   - 대기 안내: 업로드된 상담원 연결 대기 음원 전체(약 5.5초)

[설치]
1. ZIP 압축을 풉니다.
2. 프로젝트 폴더에서 Node.js LTS를 설치한 뒤 터미널을 엽니다.
3. npm install
4. npm start
5. 로컬에서는 콘솔에 표시된 HTTPS 주소로 접속합니다. 마이크 사용은 HTTPS가 필요합니다.

[Render 배포]
- Root Directory: 프로젝트 루트( package.json 과 server.js 가 있는 위치 )
- Build Command: npm install
- Start Command: npm start
- Render는 PORT 환경변수를 제공하므로 별도 포트 입력은 하지 않습니다.
- 녹음 파일을 유지하려면 Render의 Persistent Disk를 연결하고 data/recordings 경로를 디스크 마운트 경로에 맞춰야 합니다. 기본 인스턴스 파일시스템은 재배포/재시작 후 보존을 보장하지 않습니다.

[TURN 설정 - 통화 연결 개선에 권장]
Render Environment에 아래 항목을 추가합니다.
- TURN_URLS: 예) turn:turn.example.com:3478?transport=udp,turns:turn.example.com:5349?transport=tcp
- TURN_SHARED_SECRET: coturn의 use-auth-secret 에 설정한 동일한 secret
서버가 1시간 유효한 TURN REST 사용자명/비밀번호를 발급합니다.
정적 계정 방식만 제공되는 TURN 서버라면 TURN_USERNAME 과 TURN_CREDENTIAL 을 설정할 수 있습니다.
TURN 서버가 없으면 STUN만 사용하므로 일부 NAT/방화벽 환경에서 연결이 실패할 수 있습니다.

[중요한 운영 주의]
- 현재는 기능 검증용 프로토타입입니다. 기본 공무원 비밀번호가 공통으로 설정되어 있으므로 실제 시민 서비스에 공개하기 전에 반드시 개별 계정/비밀번호와 관리자 인증을 구현해야 합니다.
- 녹음은 양측이 동의해야 시작됩니다. 녹음 파일에는 음성 및 개인정보가 포함될 수 있으므로 보관기간, 접근권한, 삭제절차, 고지문을 기관 정책과 관련 법령에 맞게 정해야 합니다.
- 현재 녹음 파일은 서버의 data/recordings 폴더에 저장됩니다. 암호화 저장, 관리자 다운로드/삭제 화면, 자동 보존기간 만료 삭제는 아직 구현하지 않았습니다.
- ARS로 전달되는 고유번호/인증번호는 상담원 화면에 표시됩니다. 민감정보는 실제 운영 전에 마스킹/접근통제/로그 제외 정책을 추가해야 합니다.
- 대기열은 서버 메모리 기반입니다. 서버가 재시작되면 대기열은 초기화됩니다.
- 이 환경에서는 npm 패키지 설치가 시간 초과되어 실제 서버 구동 및 두 기기 간 통화 테스트까지 수행하지 못했습니다. JavaScript 문법, HTML 요소 참조, ZIP 무결성 및 음원 파일은 검사했습니다. 실제 통화는 배포 후 별도 네트워크의 기기 2대로 검증해야 합니다.


V17.4 AUDIO FIX NOTES
- ARS fee/guide/number prompt playback now uses a shared Web Audio context and decoded audio buffers, reducing mobile Safari autoplay interruptions.
- Queue playback now plays queue-announcement.mp3 once, then loops hold.mp3 (with queue.mp3 fallback) for 25 seconds, and repeats the announcement/music cycle.
- Queue audio is stopped and invalidated on queue-connected and hangup; stale callbacks cannot restart audio.
- ARS prompt timers and speech synthesis are cancelled during call cleanup.
- Tap the audio notice if the browser has suspended audio playback.


[V17.5 추가 수정]
1. 모바일 대기음악: Web Audio 재생이 중단되거나 디코딩에 실패하면 HTMLAudio 재생으로 대체합니다. 대기 안내 1회 후 보류 음악을 25초 재생하고 반복합니다.
2. ARS 상담원 버튼: 한 번 전송해도 패널과 버튼을 유지합니다. 고유번호/인증번호를 바꾸어 반복 요청할 수 있습니다.
3. 시민 번호 입력: 전송 후 입력창을 비우고 화면을 유지합니다. 같은 통화 중 번호를 여러 차례 전송할 수 있습니다.
4. ARS 음성 안내: 한국어 음성 선택 및 오류 처리를 보강했습니다. 브라우저에 한국어 음성이 없거나 음성 합성이 차단되면 화면 안내를 따르도록 표시합니다.
5. 대기열이 해제되거나 통화가 종료되면 Web Audio와 HTMLAudio 재생을 모두 중지합니다.

주의: 모바일 Safari/Chrome 실제 기기 재생 테스트는 별도로 필요합니다. iOS에서 소리가 차단되면 대기 중 화면을 한 번 터치해 오디오 컨텍스트를 다시 활성화하세요.


V19.0 추가 안내
- SQLite DB 파일: DATA_DIR/tongyeong.sqlite
- Render에서는 Persistent Disk Mount Path=/var/data, 환경변수 DATA_DIR=/var/data 설정
- 관리자 화면(/admin.html)에 통화 이력 및 녹음 관리(재생/다운로드/삭제) 추가
- 녹음 거부 시 양측 통화 즉시 종료
- MP3 자동 변환(ffmpeg-static). 변환 실패 시 원본 오디오 보존
