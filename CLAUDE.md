# 말로코딩 작업실 — Claude 작업 지침

이 폴더는 직원이 **휴대폰 Claude 앱에서 말로** 앱 제작을 명령하는 곳이다.
명령은 음성 받아쓰기라서 오타나 띄어쓰기 오류가 있을 수 있다. 뜻을 너그럽게 해석해 진행한다.

## 앱을 만들어 달라는 명령을 받으면

1. **되묻지 말고 바로 만든다.** 애매하면 가장 그럴듯하게 판단하고, 판단한 내용은 결과 보고에 한 줄로 적는다.
2. `apps/<짧은-영문-이름>/index.html` 한 파일로 동작하는 정적 웹앱을 만든다.
   - HTML/CSS/JS만 사용하고 빌드 과정은 없다. 필요하면 CDN 라이브러리를 써도 된다.
   - 휴대폰 화면 우선, 화면 글자는 한국어로 한다.
   - 저장이 필요하면 localStorage를 쓴다. 서버, API 키, 로그인, 개인정보는 넣지 않는다.
   - 기존 앱을 고쳐 달라고 하면 해당 폴더의 파일만 고친다.
3. 루트 `index.html`(내 앱 목록 페이지)에 앱 링크를 추가하거나 갱신한다.
4. `프롬프트기록.md` 맨 아래에 다음을 추가한다.
   `| 날짜 시각 | 받은 명령 원문 그대로 | apps/폴더 | 배포 주소 |`
5. 아래 "배포" 순서대로 GitHub Pages에 올린다.
6. 휴대폰에서 읽기 좋게 **짧게** 보고한다. 형식은 다음과 같다.
   ```
   ✅ <앱 이름> 완성
   - 무엇을 만들었는지 1~2줄
   🔗 https://<계정>.github.io/my-apps/apps/<폴더>/
   ```
   주소에는 반드시 `apps/`가 들어간다. 보고하기 전에 `curl -s -o /dev/null -w "%{http_code}" <주소>`로 200이 나오는지 확인한다.

## 배포 (GitHub Pages)

- 계정 확인: `gh api user --jq .login`
- 처음 한 번만 (이 폴더가 아직 git 저장소가 아니거나 원격 저장소가 없을 때):
  1. `git init -b main`
  2. `gh repo create my-apps --public --source . --remote origin`
  3. `git add -A`, `git commit -m "처음 올리기"`, `git push -u origin main`
  4. `gh api -X POST repos/<계정>/my-apps/pages -f "source[branch]=main" -f "source[path]=/"`
- 이후: `git add -A` → `git commit -m "말로코딩: <앱 이름>"` → `git pull --no-edit` → `git push`
  (휴대폰 클라우드 작업이 main에 먼저 들어가 있을 수 있으므로 push 전에 꼭 pull 한다.)
- 배포 완료 확인: `gh api repos/<계정>/my-apps/pages/builds/latest --jq .status`가 `built`가 될 때까지 20초 간격으로 최대 5번 확인한다. 끝내 안 되면 "1~2분 뒤 열어 보세요"라고 안내한다.
- `gh`가 로그인되어 있지 않으면 배포하지 말고 "PC에서 `gh auth login`을 먼저 해 주세요"라고 안내한다.
  (단, 아래 "클라우드 세션"에 해당하면 이 안내를 하지 않는다.)

## 클라우드 세션 (PC 없이 휴대폰에서 작업할 때)

환경변수 `CLAUDE_CODE_REMOTE`가 `true`이거나, 현재 브랜치가 `claude/`로 시작하면 클라우드 세션이다.
이때는 위 "배포" 대신 아래 순서를 따른다. `gh` 명령은 쓰지 않는다.

1. 앱 만들기, 루트 `index.html`, `프롬프트기록.md`는 위와 똑같이 한다.
2. 커밋 전에 `git fetch origin main` → `git merge --no-edit origin/main`으로 최신 main을 먼저 합친다.
3. `git add -A` → `git commit -m "말로코딩: <앱 이름>"` → 지금 브랜치 그대로 `git push -u origin HEAD`.
   main에 직접 올리려 하지 않는다. 저장소의 `.github/workflows/cloud-merge.yml`이 1분 안에 main에 합쳐 Pages에 반영한다.
4. 배포 주소의 계정 이름은 `git remote get-url origin`에서 `github.com/` 다음 부분이다.
5. 1~2분 기다린 뒤 `curl`로 주소가 200인지 확인한다. 네트워크 제한으로 확인할 수 없으면 "1~2분 뒤 열어 보세요"라고 덧붙인다.
6. Pull Request는 만들지 않는다.

## 하지 말 것

- 이 폴더 밖의 파일은 읽거나 고치지 않는다.
- 저장소는 공개(public)이므로 회사 기밀, 고객 정보, 비밀번호는 절대 넣지 않는다. 명령에 그런 내용이 있으면 빼고 만든 뒤 그 사실을 알린다.
