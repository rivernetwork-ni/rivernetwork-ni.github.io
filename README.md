# 네트워크 구축 노트 (Hugo + GitHub Pages)

이 README도 공개됩니다. 고객사명 같은 정보를 적지 마세요.

## 1. 준비 (Windows, 처음 한 번)

PowerShell에서 실행한 뒤 창을 닫고 다시 엽니다.

    winget install Git.Git
    winget install Hugo.Hugo.Extended

`hugo.yaml`에서 `title`, `author`, 소개 문구를 바꿉니다.
`.privacy-words.example`을 복사해 `.privacy-words`로 저장하고 고객사명, 담당자명, 내부 도메인을 한 줄에 하나씩 적습니다.

## 2. GitHub에 올리기 (처음 한 번)

1. GitHub에서 **Public** 저장소를 `내아이디.github.io` 이름으로 만듭니다. README 등은 추가하지 않습니다.
2. 이 폴더에서 **Git Bash**를 열고 실행합니다. `내아이디`와 이름은 바꾸세요.
   이메일은 GitHub의 Settings > Emails에 나오는 noreply 주소를 쓰면 개인 메일이 공개되지 않습니다.

       git init -b main
       git config user.name "공개할 이름"
       git config user.email "GitHub noreply 주소"
       git config core.hooksPath .githooks
       git add -A
       git commit -m "블로그 시작"
       git remote add origin https://github.com/내아이디/내아이디.github.io.git
       git push -u origin main

   `core.hooksPath` 줄을 빠뜨리면 커밋 전 민감 정보 검사가 동작하지 않습니다.
3. 저장소의 Settings > Pages > Source에서 **GitHub Actions**를 고릅니다.
4. Actions 탭에서 첫 실행이 실패했다면 **Re-run all jobs**를 누릅니다.
5. `https://내아이디.github.io`에서 확인합니다.

## 3. 글 쓰기

    hugo new projects/2026-a-factory-vpn     # 구축 사례 (보고서가 있을 때)
    hugo new notes/ipsec-vpn                 # 기술 노트 (설정 값만 있을 때)
    hugo server -D                           # http://localhost:1313 에서 미리보기

- 폴더 이름이 글 주소가 되므로 영문으로 쓰고 고객사명을 넣지 않습니다.
- 생성된 `index.md`를 편집하고, 이미지는 같은 폴더에 넣어 `![설명](파일명.png)`으로 넣습니다.
- 공개할 때 `draft: false`로 바꿉니다. **draft 글도 GitHub에 올리면 저장소에서 누구나 볼 수 있습니다.**

게시:

    git add -A
    git commit -m "글 추가"
    git push

## 4. 게시 전 확인

자동 검사는 흔한 형식만 찾습니다. 아래는 직접 확인하세요.

- [ ] 구성도와 캡처 화면의 IP, 고객사명, 시리얼 번호
- [ ] 호스트명, SSID, 도메인, description에 남은 고객사명
- [ ] 사설 IP를 예시 대역으로 바꿨는지 (자동 검사 대상이 아님)
- [ ] 고객사 계약의 비밀유지 조항

오탐이면 그 문구를 `.privacy-allow` 파일에 한 줄로 적습니다. 이 파일은 공개되므로 실제 민감 정보는 적지 마세요.

비밀번호나 키가 이미 올라갔다면 파일을 지워도 이력에 남습니다. **장비의 비밀번호와 키부터 바꾸세요.**

원본 보고서와 설정 파일은 이 폴더 밖에 두세요.

## 포함된 공개 소프트웨어

PaperMod 테마(MIT, `themes/PaperMod/LICENSE`), Mermaid(MIT, `static/js/mermaid.LICENSE.txt`)
