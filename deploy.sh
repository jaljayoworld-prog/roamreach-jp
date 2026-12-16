#!/bin/bash
# RoamReach 일본어 사이트 → GitHub Pages 배포 (저장소가 이미 존재해야 함)
# 사용법: bash deploy.sh
set -e
REPO="${REPO:-jaljayoworld-prog/roamreach-jp}"
cd "$(dirname "$0")"

git init -q 2>/dev/null || true
git checkout -q -B main 2>/dev/null || git checkout -q main
git add -A
git -c user.name="Hyunji J." -c user.email="juhwaji@naver.com" commit -q -m "Add Japanese landing page" || echo "(no changes to commit)"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${REPO}.git"
git -c credential.helper='!gh auth git-credential' push -u origin main

# GitHub Pages 활성화 (이미 켜져 있으면 무시)
gh api -X POST "repos/${REPO}/pages" -f "source[branch]=main" -f "source[path]=/" 2>&1 | head -5 || true

echo "=== Pages 상태 ==="
gh api "repos/${REPO}/pages" --jq '{status,html_url,cname}' 2>&1 || true
echo "=== 접속 확인 (최대 3분 대기) ==="
for i in $(seq 1 18); do
  code=$(curl -s -o /tmp/roamreach_jp_check.html -w '%{http_code}' -L "https://jaljayoworld-prog.github.io/roamreach-jp/")
  echo "try $i: HTTP $code"
  if [ "$code" = "200" ] && grep -q "RoamReach Studio" /tmp/roamreach_jp_check.html; then
    echo "OK: https://jaljayoworld-prog.github.io/roamreach-jp/ (일본어 페이지 확인)"
    exit 0
  fi
  sleep 10
done
echo "아직 200이 아님 — Pages 빌드 로그 확인 필요"
gh api "repos/${REPO}/pages/builds/latest" 2>&1 | head -20 || true
