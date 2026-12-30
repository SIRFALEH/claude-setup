#!/bin/bash
# Full install of user-level Claude Code skills, plugins and MCP servers. Run by the environment setup script on each fresh container.
# Network hosts this setup relies on. They are NOT set by this script: they live in the
# Default environment's "allowed hosts" (claude.ai environment settings). Re-add them there if lost.
#   explainer-video / MoneyPrinterTurbo voice: speech.platform.bing.com
#   Agent Reach: www.youtube.com api.bilibili.com www.v2ex.com mcp.exa.ai r.jina.ai cloakbrowser.dev
#   Antigravity docs: antigravity.google   Skill sources: nuqtaacademy.com
#   MCP / tools: api.open-meteo.com geocoding-api.open-meteo.com archive-api.open-meteo.com mcp.context7.com 21st.dev
#     www.canva.com media.canva.com api.us.elevenlabs.io kling.ai v15-kling.klingai.com s15-kling.klingai.com
#   Instagram: www.instagram.com i.instagram.com scontent-iad3-1.cdninstagram.com scontent-iad3-2.cdninstagram.com scontent-iad6-1.cdninstagram.com
cd "$HOME" || exit 0
log=/tmp/claude-setup.log
sk() { npx -y skills add "$@" -g -a claude-code -y >>"$log" 2>&1 || echo "skills failed: $*" >>"$log"; }
sk anthropics/skills --skill '*'
sk vercel-labs/agent-skills --skill '*'
sk mattpocock/skills --skill grill-me grilling ea
sk vercel-labs/skills --skill find-skills
sk https://github.com/anthropics/claude-plugins-official --skill '*'
sk remotion-dev/skills
sk heygen-com/hyperframes --skill '*'
sk mitsuhiko/agent-stuff --skill '*'
sk https://github.com/personamanagmentlayer/pcl --skill '*'
sk usestrix/strix; sk wheresryan22/anatomy
sk https://github.com/cloudflare/security-audit-skill; sk cloudai-x/threejs-skills
sk https://github.com/garethmanning/education-agent-skills --skill '*'
sk fal-ai-community/skills --skill '*'
sk elevenlabs/skills --skill migration
sk kostja94/marketing-skills --skill '*'
sk paperclipai/paperclip --skill agentmail complain microsoft-teams paperclip paperclip-board paperclip-converting-plans-to-tasks paperclip-create-agent paperclip-lite
sk paperclipai/paperclip --skill paperclip-proactive-automation para-memory-files slack suggestion-box
for r in kajisho5/ffmpeg-skill AgriciDaniel/claude-shorts kurbaitaev/ghost-editor charlie947/motion-graphics-skills; do sk $r --skill '*'; done
# '*' also pulls skills that plugins already provide: drop those standalone copies
for s in onboarding tdd-workflow content-strategy copywriting influencer-marketing link-building pricing-strategy programmatic-seo public-relations seo-audit; do
  rm -rf "$HOME/.claude/skills/$s"; done
# heygen-com/skills: the skills CLI fails on its marketplace file, so copy the three skill folders
H=$(mktemp -d)
git clone -q --depth 1 https://github.com/heygen-com/skills "$H" >>"$log" 2>&1
for s in heygen-video heygen-avatar heygen-translate; do
  [ -e "$HOME/.claude/skills/$s" ] || cp -r "$H/$s" "$HOME/.claude/skills/$s" 2>>"$log"
done; rm -rf "$H"
# website-rebuilder (pantheonmarketing): skill + its scripts, Python deps matched to the preinstalled Chromium
W="$HOME/.claude/skills/website-rebuilder"
if [ ! -e "$W" ]; then H=$(mktemp -d)
  git clone -q --depth 1 https://github.com/pantheonmarketing/claude-website-rebuilder "$H" >>"$log" 2>&1
  cp -r "$H/skills/website-rebuilder" "$W" && cp -r "$H/scripts" "$W/scripts"; rm -rf "$H"
  sed -i 's|^Run Claude Code from the repo folder so it can use `scripts/`.|& (Scripts: ~/.claude/skills/website-rebuilder/scripts/)|' "$W/SKILL.md"
fi
PV=$(node -p "require('playwright/package.json').version" 2>/dev/null)
pip install -q "playwright${PV:+==$PV}" pillow >>"$log" 2>&1
# explainer-video (doorlessai): repo in ~/tools, npm deps, skill linked into ~/.claude/skills
E="$HOME/tools/explainer-video"
[ -d "$E" ] || git clone -q --depth 1 https://github.com/doorlessai/explainer-video "$E" >>"$log" 2>&1
[ -d "$E" ] && npm --prefix "$E" install --no-fund --no-audit >>"$log" 2>&1
[ -e "$HOME/.claude/skills/explainer-video" ] || ln -s "$E/skills/explainer-video" "$HOME/.claude/skills/explainer-video"
pip install -q edge-tts >>"$log" 2>&1  # free neural TTS for explainer-video (needs speech.platform.bing.com allowed)
pip install -q scipy >>"$log" 2>&1  # explainer-video's mix_master.py (music + effects)
# explainer-video tts_align: Arabic preset (Fahed) and route edge-tts through the session proxy
T="$E/core/audio/tts_align.py"
[ -f "$T" ] && { grep -q '"ar": "ar-KW-FahedNeural"' "$T" || sed -i 's|^    "en": "en-US-ChristopherNeural",|    "ar": "ar-KW-FahedNeural",\n    "en": "en-US-ChristopherNeural",|' "$T"; }
[ -f "$T" ] && { grep -q 'proxy=os.environ.get("HTTPS_PROXY")' "$T" || sed -i 's|boundary="WordBoundary")|boundary="WordBoundary", proxy=os.environ.get("HTTPS_PROXY"))|' "$T"; }
# Skills kept in this repo (skills/<name>/SKILL.md): copy them, since the clone is deleted after setup
cp -r "$(dirname "$0")"/skills/* "$HOME/.claude/skills/" 2>>"$log"
# Agent Reach (Panniantong): official GitHub release via uv (never the unrelated PyPI package); setup links its skill
uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip >>"$log" 2>&1 || echo "agent-reach install failed" >>"$log"
"$HOME/.local/bin/agent-reach" setup >>"$log" 2>&1 || echo "agent-reach setup failed" >>"$log"
# MoneyPrinterTurbo app (used by the moneyprinterturbo-video skill): ~1.3 GB of Python deps via uv
M="$HOME/MoneyPrinterTurbo"
[ -d "$M" ] || git clone -q --depth 1 https://github.com/harry0703/MoneyPrinterTurbo "$M" >>"$log" 2>&1
if [ -d "$M" ]; then
  [ -f "$M/config.toml" ] || cp "$M/config.example.toml" "$M/config.toml"
  (cd "$M" && UV_LOCK_TIMEOUT=600 uv sync --frozen >>"$log" 2>&1) || echo "MoneyPrinterTurbo uv sync failed" >>"$log"
  F="$M/resource/fonts"; G=https://raw.githubusercontent.com/google/fonts/main/ofl/tajawal
  [ -f "$F/Tajawal-Bold.ttf" ] || { curl -fsSL -o "$F/Tajawal-Bold.ttf" "$G/Tajawal-Bold.ttf"; curl -fsSL -o "$F/Tajawal-OFL.txt" "$G/OFL.txt"; } >>"$log" 2>&1
  A="$M/app/providers/tts/azure.py"  # route edge-tts through the session proxy
  grep -q '"proxy": os.environ.get("HTTPS_PROXY")' "$A" || sed -i 's|    communicate_kwargs = {"rate": rate_str}|    communicate_kwargs = {"rate": rate_str, "proxy": os.environ.get("HTTPS_PROXY")}|' "$A"
fi
mk() { claude plugin marketplace add "$1" >>"$log" 2>&1 || true; }
pl() { claude plugin install "$1" >>"$log" 2>&1 || echo "plugin failed: $1" >>"$log"; }
mk https://github.com/zarazhangrui/frontend-slides; pl frontend-slides@frontend-slides
mk Jellypod-Inc/school-skills; pl school-skills@jellypod
mk anthropics/knowledge-work-plugins
pl small-business@knowledge-work-plugins
mk phuryn/pm-skills; pl pm-product-strategy@pm-skills; pl pm-market-research@pm-skills; pl pm-execution@pm-skills
mk rebelytics/one-skill-to-rule-them-all; pl task-observer@one-skill-to-rule-them-all
mk addyosmani/agent-skills; pl agent-skills@addy-agent-skills
mk upstash/context7; pl context7@context7-marketplace
mk Graphify-Labs/graphify; pl graphify@graphify
mk blader/humanizer; pl humanizer@humanizer
mk coreyhaines31/marketingskills; pl marketing-skills@marketingskills
mk cathrynlavery/diagram-design; pl diagram-design@diagram-design
mk bradautomates/claude-video; pl watch@claude-video
command -v yt-dlp >/dev/null 2>&1 || "$HOME/.local/bin/uv" tool install "yt-dlp[default]" >>"$log" 2>&1 || echo "yt-dlp failed" >>"$log"
mk Nutlope/hallmark; pl hallmark@hallmark
mk pbakaus/impeccable; pl impeccable@impeccable
mk DietrichGebert/ponytail; pl ponytail@ponytail
mk mattpocock/skills; pl mattpocock-skills@mattpocock
mk erkamyaman/unslopovich; pl unslop-anything@unslop-anything
mk microsoft/TokenEconomizer; pl tokeneconomizer@tokeneconomizer
TE=$(ls -d "$HOME"/.claude/plugins/cache/tokeneconomizer/tokeneconomizer/*/scripts/te 2>/dev/null | sort -V | tail -1)
[ -n "$TE" ] && "$TE" config --global set toolprune=propose >>"$log" 2>&1
mk affaan-m/ECC; claude plugin install ecc@ecc --config hooks_enabled=false >>"$log" 2>&1 || echo "plugin failed: ecc" >>"$log"
mk patch-gg/pixelfx; pl pixelfx@pixelfx
mk elevenlabs/plugin; pl elevenlabs@elevenlabs
mk greensock/gsap-skills; pl gsap-skills@gsap-skills; mk jordanrendric/claude-video-vision; pl claude-video-vision@claude-video-vision
mk morluto/rea; pl rea@rea  # REA reverse-engineering plugin (npm rea-agents)
mk thedotmack/claude-mem; pl claude-mem@thedotmack
V=$(ls "$HOME/.claude/plugins/cache/thedotmack/claude-mem" 2>/dev/null | sort -V | tail -1)
[ -n "$V" ] && CLAUDE_MEM_TELEMETRY=0 CLAUDE_MEM_ONLINE_OPTIN=false timeout 600 npx -y "claude-mem@$V" install --ide claude-code --provider claude </dev/null >>"$log" 2>&1
claude mcp get open-meteo >/dev/null 2>&1 || claude mcp add -s user open-meteo -- npx -y -p open-meteo-mcp-server open-meteo-mcp-server >>"$log" 2>&1
claude mcp get 21st >/dev/null 2>&1 || claude mcp add --scope user --transport http 21st https://21st.dev/api/mcp >>"$log" 2>&1
# task-observer activation (references/environments.md): workspace, CLAUDE.md block, SessionStart hook
S=$(ls -d "$HOME"/.claude/plugins/cache/one-skill-to-rule-them-all/task-observer/*/skills/task-observer 2>/dev/null | sort -V | tail -1)
W="$HOME/.claude"
if [ -n "$S" ]; then
  F="$S/references/environments.md"
  mkdir -p "$W/skill-observations/observation-log/archive" "$W/hooks"
  [ -e "$W/skill-observations/last-review-date.txt" ] || echo never > "$W/skill-observations/last-review-date.txt"
  [ -e "$W/CLAUDE.md" ] || awk '/^### The activation block/{f=1} f&&/^```text/{p=1;next} p&&/^```/{exit} p' "$F" | sed "s|\[ABSOLUTE PATH\]|$W|" > "$W/CLAUDE.md"
  { echo '#!/bin/sh'; echo "OBS_WORKSPACE=\"$W\""; echo "OBS_SKILL_DIR=\"$S\""
    awk '/^### A session-start hook/{f=1} f&&/^```bash/{p=1;next} p&&/^```/{exit} p' "$F" | tail -n +2; } > "$W/hooks/task-observer-session-start.sh"
fi
# settings: disable synced task-observer, keep transcripts 365 days, claude-mem telemetry off, register hook once
# REA analysis engines: Ghidra 12.2 (needs JDK 25), JADX headless MCP 0.8.0, Kuna 1.1000 (official GitHub releases)
RE="$HOME/tools/re"; mkdir -p "$RE" "$HOME/.local/bin"
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openjdk-25-jdk-headless >>"$log" 2>&1 || echo "jdk25 failed" >>"$log"
GH=https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_12.2_build/ghidra_12.2_PUBLIC_20261016.zip
[ -d "$RE/ghidra_12.2_PUBLIC" ] || { curl -fsSL -o "$RE/g.zip" "$GH" && unzip -q "$RE/g.zip" -d "$RE"; rm -f "$RE/g.zip"; } >>"$log" 2>&1
J=jadx-headless-mcp-0.8.0-all.jar
[ -f "$RE/$J" ] || curl -fsSL -o "$RE/$J" "https://github.com/1013503897/jadx-headless-mcp/releases/download/v0.8.0/$J" >>"$log" 2>&1
K=kuna-v1.1000-linux-x86_64-musl
[ -x "$HOME/.local/bin/kuna" ] || { curl -fsSL "https://github.com/Noelo-Lab/kuna/releases/download/v1.1000/$K.tar.gz" | tar -xz -C "$RE" "$K/kuna" && install -m 755 "$RE/$K/kuna" "$HOME/.local/bin/kuna"; rm -rf "$RE/$K"; } >>"$log" 2>&1
python3 - <<'EOF'
import json, os
p = os.path.expanduser('~/.claude/settings.json')
d = json.load(open(p)) if os.path.exists(p) else {}
d.setdefault('enabledPlugins', {})['task-observer@synced'] = False
d['cleanupPeriodDays'] = 365
d.setdefault('env', {})['CLAUDE_MEM_TELEMETRY'] = '0'
d['env'].update({'JAVA_HOME': '/usr/lib/jvm/java-25-openjdk-amd64', 'GHIDRA_INSTALL_DIR': os.path.expanduser('~/tools/re/ghidra_12.2_PUBLIC'), 'REA_JADX_MCP_JAR': os.path.expanduser('~/tools/re/jadx-headless-mcp-0.8.0-all.jar'), 'REA_KUNA_COMMAND': os.path.expanduser('~/.local/bin/kuna')})  # REA engines
ss = d.setdefault('hooks', {}).setdefault('SessionStart', [])
cmd = 'sh ' + os.path.expanduser('~/.claude/hooks/task-observer-session-start.sh')
if not any(h.get('command') == cmd for e in ss for h in e.get('hooks', [])):
    ss.append({'hooks': [{'type': 'command', 'command': cmd}]})
json.dump(d, open(p, 'w'), indent=2)
EOF
exit 0
