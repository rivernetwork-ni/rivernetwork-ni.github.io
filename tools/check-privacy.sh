#!/usr/bin/env bash
# 공개하면 안 되는 정보를 찾습니다. 보조 수단이므로 게시 전에 직접 확인도 해야 합니다.
#   bash tools/check-privacy.sh            모든 글 검사
#   bash tools/check-privacy.sh --staged   커밋하려는 파일만 검사
# .privacy-words : 고객사명 등 금지어(한 줄에 하나). GitHub에 올라가지 않습니다.
# .privacy-allow : 오탐으로 확인한 문구(한 줄에 하나). 이 문구가 있는 줄은 건너뜁니다.
cd "$(dirname "$0")/.." || exit 2
staged=0; [ "${1:-}" = "--staged" ] && staged=1
bad=0; images=0
report() { bad=1; printf '%s\n' "$2" | cut -c1-160 | sed "s|^|[$1] $file:|"; }
list() { if [ $staged = 1 ]; then git diff --cached --name-only --diff-filter=ACMR -z; else find . -type f -not -path './.git/*' -not -path './public/*' -print0; fi; }

SECRET='(password|passwd|passphrase|secret|pre-?shared-?key|psk(-?secret|-?key)?|wpa-passphrase|community|private-key|server-key|encrypted-password|auth-?key|api-?key|token)["'"'"']?([[:space:]]*[:=]|[[:space:]])[[:space:]]*["'"'"']?([0-9] )?[^[:space:]"'"'"'<*|]{3,}'
HASH='(\$(1|5|6|8|9|14)\$[^[:space:]]{6,}|BEGIN [A-Z ]*(PRIVATE KEY|CERTIFICATE)|(^|[[:space:]])ENC [A-Za-z0-9+/=]{12,}|key (0|6|7|ascii|hex) [^[:space:]<*]{3,}|snmp-server host .+|(radius|tacacs).* key [^[:space:]<*]{3,}|(비밀번호|패스워드|암호|공유 ?키)[[:space:]]*[:=|][[:space:]]*[^[:space:]<*|]{3,})'
SERIAL='(serial[ -]?(number|no|num)?|S/N|시리얼( ?번호)?)["]?[[:space:]]*[:=|][[:space:]]*[A-Z0-9-]{7,}'

while IFS= read -r -d '' file; do
  file=${file#./}
  case "$file" in themes/*|tools/*|.git*|static/js/*|README.md|.privacy-*) continue;; esac
  lower=$(printf '%s' "$file" | tr 'A-Z' 'a-z')
  case "$lower" in
    *.cfg|*.conf|*.config|*.bak|*.backup|*.log|*.pcap|*.pcapng|*.ppt|*.pptx|*.doc|*.docx|*.xls|*.xlsx|*.hwp|*.hwpx|*.pdf|*.zip|*.7z|*.vsd|*.vsdx|*.pem|*.key|*.pfx|*.p12)
      report "원본 파일" "이 형식의 파일은 올리지 마세요"; continue;;
    *.png|*.jpg|*.jpeg|*.gif|*.webp) images=$((images+1)); continue;;
  esac
  if [ $staged = 1 ]; then text=$(git show ":$file" | tr -d '\000' | grep -n ''); else text=$(tr -d '\000' < "$file" | grep -n ''); fi
  [ -s .privacy-allow ] && text=$(printf '%s\n' "$text" | grep -vFf <(tr -d '\r' < .privacy-allow | grep -v '^[[:space:]]*$'))
  hit=$(printf '%s\n' "$text" | grep -iE -- "$SECRET") && report "비밀번호·키" "$hit"
  hit=$(printf '%s\n' "$text" | grep -E -- "$HASH") && report "해시·인증서·키" "$hit"
  hit=$(printf '%s\n' "$text" | grep -iE -- "$SERIAL") && report "시리얼 번호" "$hit"
  # 사설·문서용·특수 대역과 넷마스크를 뺀 IPv4
  hit=$(printf '%s\n' "$text" | awk '{
    s=$0; while (match(s,/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)) {
      ip=substr(s,RSTART,RLENGTH); s=substr(s,RSTART+RLENGTH); split(ip,a,".")
      if (a[1]>255||a[2]>255||a[3]>255||a[4]>255) continue
      if (a[1]==0||a[1]==10||a[1]==127||a[1]>=224) continue
      if (a[1]==172&&a[2]>=16&&a[2]<=31) continue
      if (a[1]==192&&a[2]==168) continue
      if (a[1]==169&&a[2]==254) continue
      if ((a[1]==192&&a[2]==0&&a[3]==2)||(a[1]==198&&a[2]==51&&a[3]==100)||(a[1]==203&&a[2]==0&&a[3]==113)) continue
      if (ip=="8.8.8.8"||ip=="8.8.4.4"||ip=="1.1.1.1") continue
      print; break } }')
  [ -n "$hit" ] && report "공인 IP" "$hit"
  if [ -s .privacy-words ]; then
    words=$(tr -d '\r' < .privacy-words | grep -vE '^[[:space:]]*(#|$)')
    if [ -n "$words" ]; then
      hit=$(printf '%s\n' "$text" | grep -iF -- "$words") && report "금지어" "$hit"
      printf '%s\n' "$file" | grep -qiF -- "$words" && report "금지어" "파일 이름에 포함됨"
    fi
  fi
done < <(list)

[ $images -gt 0 ] && echo "이미지 ${images}개는 자동으로 검사할 수 없습니다. IP, 고객사명, 시리얼 번호가 보이는지 직접 확인하세요."
if [ $bad = 1 ]; then
  echo; echo "민감 정보로 보이는 내용이 있어 중단했습니다. 삭제하거나 <PSK>처럼 바꾼 뒤 다시 시도하세요."
  exit 1
fi
echo "민감 정보 검사 통과"
