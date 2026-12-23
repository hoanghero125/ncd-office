#!/usr/bin/env bash
# Says whether a change touches anything an attacker or a careless input could
# reach, so that starting ncd:security does not depend on someone's judgment.
#
#   bash attack-surface.sh <base> [<repo or worktree>]
#
# Looks at the lines added since <base> (committed or not) and at new files.
# First line of the output: "SURFACE FOUND: run ncd:security" with one example
# per kind below it, or "NO SURFACE". Exit 2 when it could not look.
# It errs on the side of finding something: an audit too many is cheap.

base=${1:?usage: attack-surface.sh <base> [<repo>]}; repo=${2:-.}
cd "$repo" 2>/dev/null && git rev-parse --verify -q "$base^{commit}" >/dev/null || { echo "attack-surface: no such base or repository" >&2; exit 2; }

# Text that cannot be attacked: documents, pictures, translations, tests.
skip='(^|/)(tests?|__tests__|spec|specs|e2e[^/]*|fixtures|docs?|locales?|i18n|\.team)/|\.(md|mdx|txt|rst|svg|png|jpe?g|gif|webp|ico|woff2?|css|scss|snap|po|docx|pptx|xlsx|pdf)$|(^|/)(test_[^/]*|[^/]*[._-](test|spec)\.[a-z]+|conftest\.py|CHANGELOG[^/]*|LICENSE[^/]*)$'

names=$( { git diff --name-only --diff-filter=d "$base"; git ls-files --others --exclude-standard; } | sort -u)
code=$(grep -vE "$skip" <<<"$names")
added=$( { git diff -U0 --no-color --diff-filter=d "$base" | awk -v OFS=: '/^\+\+\+ /{f=substr($0,7);next} /^@@/{split($3,a,",");n=substr(a[1],2)+0;next} /^\+/{print f,n++,substr($0,2)}'
  git ls-files --others --exclude-standard | while IFS= read -r f; do [[ -f $f ]] && grep -HnI '' -- "$f" 2>/dev/null | head -5000; done; } \
  | SKIP=$skip awk '{f=$0; sub(/:[0-9]+:.*/,"",f)} f !~ ENVIRON["SKIP"]' | grep -vE ':[0-9]+:[[:space:]]*(#|//|\*|/\*|<!--)')

out=""
hit() { # <kind> <pattern on added lines>
  local m; m=$(grep -m1 -E "$2" <<<"$added") || return
  out+="- $1: $(sed -E "s/[\"'][A-Za-z0-9_\/+=.-]{16,}[\"']/\"...\"/g" <<<"$m" | cut -c1-150)"$'\n'
}
file() { # <kind> <pattern on file names>
  local m; m=$(grep -m1 -E "$2" <<<"$names") || return
  out+="- $1: $m"$'\n'
}

hit "reads files or outside data"   '\bopen\([^)]*(path|file|name|encoding|["'\''](r|w|a|x)b?\+?["'\''])|read_(csv|excel|json|text|bytes|parquet)|csv\.(reader|DictReader)|(json|yaml|toml|pickle|marshal)\.(loads?|safe_load|parse)|JSON\.parse\(|readFile|createReadStream|FileReader|FormData|multipart|UploadFile|upload(ed)?_?[fF]ile|type=.file|(sys|process)\.argv|argparse|\bstdin\b|os\.environ|process\.env|zipfile|tarfile|XMLParser|etree|BufferedReader|ReadAllText|\$_(GET|POST|FILES|REQUEST)'
hit "takes a request"               '@(app|router|api|bp|blueprint)\.(get|post|put|patch|delete|route|websocket)|\b(app|router|server)\.(get|post|put|patch|delete|use|all)\(|APIRouter|@(Get|Post|Put|Patch|Delete|Request)Mapping|\[Http(Get|Post|Put|Patch|Delete)|\b(req|request)\.(body|query|params|headers|cookies|files|form|args|json)\b|export (async )?function (GET|POST|PUT|PATCH|DELETE)\b|searchParams|location\.(search|hash)|postMessage|addEventListener\(.message'
hit "decides who may do what"       '\b(authenticat|authoriz|authoris|permission|privilege|is_?admin|has_?role|require_?(role|auth|login|user)|login|logout|sign_?in|session|jwt|oauth|csrf|cors|bearer|current_?user|impersonat)[a-zA-Z_]*\b'
hit "moves money or approves it"     '\b(approv(al|e|er|als|ed_by)|refund|payout|withdraw(al)?|charge_?back|spending_?limit|credit_?limit|transfer_?(amount|money|funds))[a-zA-Z_]*\b'
hit "holds secrets or uses crypto"  '\b(password|passwd|secret|api_?key|access_?token|refresh_?token|private_?key|credential|encrypt|decrypt|hmac|sha1|md5|bcrypt|argon2|signature|random\.|Math\.random)'
hit "changes stored data"           '\b(INSERT INTO|UPDATE [a-zA-Z_".]+ SET|DELETE FROM|DROP TABLE|ALTER TABLE|CREATE TABLE|TRUNCATE)\b|\.(execute|executemany|executescript|raw|query)\(|\b(migrat|op\.(add_column|drop_column|create_table))|\.(insert|upsert|delete|update)(One|Many)?\(\{|localStorage\.setItem|indexedDB|document\.cookie'
hit "runs commands or code"         '\b(subprocess|os\.system|popen|child_process|execSync|spawn(Sync)?\(|shell=True|Runtime\.getRuntime|ProcessBuilder)|(^|[^.[:alnum:]_])(eval|exec)\(|new Function\(|__import__|importlib'
hit "writes HTML or files by path"  'dangerouslySetInnerHTML|innerHTML|outerHTML|insertAdjacentHTML|document\.write|v-html|\|safe\b|mark_safe|Markup\(|writeFile|write_(text|bytes)|unlink|rmtree|rmSync|os\.(remove|rename|makedirs|path\.join)|sendFile|send_from_directory|FileResponse|StaticFiles|res\.redirect|RedirectResponse'
hit "talks to another service"      '\b(requests|httpx|aiohttp|urllib|axios|got|ky)\.(get|post|put|patch|delete|request|urlopen|create|Client|AsyncClient|stream)|HttpClient|new WebSocket|webhook|smtplib|sendmail|(Anthropic|OpenAI|Bedrock)[A-Za-z]*\(|messages\.create|tool_use|tool_choice|prompt_injection'
hit "keeps personal data"           '\b(e?mail_?address|phone_?(number|no)?|date_?of_?birth|passport|national_?id|citizen_?id|tax_?(code|id)|bank_?account|card_?number|iban|cvv|personal_?data|pii|consent|anonymi[sz]|mask_)'
file "changes what a model is told"  '(^|/)prompts?/|(^|/)[^/]*(system_?prompt|\.prompt)[^/]*$'
file "changes dependencies"          '(^|/)(package(-lock)?\.json|yarn\.lock|pnpm-lock\.yaml|bun\.lockb?|pyproject\.toml|uv\.lock|poetry\.lock|requirements[^/]*\.txt|Pipfile(\.lock)?|go\.(mod|sum)|Cargo\.(toml|lock)|Gemfile(\.lock)?|composer\.(json|lock)|[^/]+\.csproj|pom\.xml|build\.gradle(\.kts)?)$'
file "changes delivery or hosting"   '(^|/)(\.github/workflows/.*|\.gitlab-ci\.yml|Dockerfile[^/]*|docker-compose[^/]*|compose\.ya?ml|nginx[^/]*|Caddyfile|[^/]*\.tf|k8s/.*|helm/.*|vercel\.json|netlify\.toml|wrangler\.toml|\.env[^/]*|_headers)$'

if [[ -n $out ]]; then
  echo "SURFACE FOUND: run ncd:security"; printf '%s' "$out"
elif [[ -z $code ]]; then
  echo "NO SURFACE (no code changed)"
else
  echo "NO SURFACE"
fi
