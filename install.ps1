$ErrorActionPreference = "Stop"

$Repos = @(
  "https://github.com/Graphify-Labs/graphify-claude-plugin",
  "https://github.com/dietrichgebert/ponytail",
  "https://github.com/addyosmani/agent-skills",
  "https://github.com/chaseai-yt/claudex-loop",
  "https://github.com/aiwithremy/claude-skills-llm-council"
)

$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$BaseDir   = Join-Path $ClaudeDir "repos"
$SkillsDir = Join-Path $ClaudeDir "skills"

New-Item -ItemType Directory -Force -Path $BaseDir, $SkillsDir | Out-Null

Write-Host "=== Začínam inštaláciu repozitárov pre Claude (Windows) ===" -ForegroundColor Cyan

foreach ($url in $Repos) {
  $name = ($url.Split("/")[-1]) -replace "\.git$", ""
  $target = Join-Path $BaseDir $name

  Write-Host "`n--> Spracovávam: $name" -ForegroundColor Yellow

  # 1. Klonovanie alebo aktualizácia repozitára
  if (Test-Path (Join-Path $target ".git")) {
    Write-Host "    Aktualizujem existujúci repozitár..."
    git -C $target pull --quiet
  } else {
    Write-Host "    Klonujem repozitár do $target..."
    git clone --quiet $url $target
  }

  # 2. Ak ide o Claude plugin (obsahuje plugin.json)
  if ((Test-Path (Join-Path $target ".claude-plugin\plugin.json")) -or (Test-Path (Join-Path $target "plugin.json"))) {
    Write-Host "    Detegovaný Claude plugin."
    if (Get-Command claude -ErrorAction SilentlyContinue) {
      try {
        claude plugin install $target
      } catch {
        Write-Host "    [Info] Ak automatická registrácia zlyhala, pridaj plugin v Claude cez: /plugin install $target"
      }
    } else {
      Write-Host "    [Info] Claude CLI nie je v PATH. Plugin je pripravený v: $target"
    }
  }

  # 3. Hľadanie a prepojenie všetkých SKILL.md súborov do ~/.claude/skills/
  $foundSkills = 0
  $skillFiles = Get-ChildItem -Path $target -Filter "SKILL.md" -Recurse -Depth 4 -ErrorAction SilentlyContinue

  foreach ($file in $skillFiles) {
    $skillDir = $file.Directory.FullName
    $skillName = $file.Directory.Name

    if ($skillDir -eq $target) {
      $skillName = $name
    }

    $dest = Join-Path $SkillsDir $skillName
    if (Test-Path $dest) {
      Remove-Item -Path $dest -Recurse -Force
    }
    Copy-Item -Path $skillDir -Destination $dest -Recurse -Force
    Write-Host "    + Nainštalovaný skill: $skillName" -ForegroundColor Green
    $foundSkills++
  }

  # 4. Kontrola závislostí (Python / Node)
  if (Test-Path (Join-Path $target "requirements.txt")) {
    Write-Host "    [Poznámka] Repozitár obsahuje requirements.txt (pip install -r $target\requirements.txt)"
  }
  if (Test-Path (Join-Path $target "package.json")) {
    Write-Host "    [Poznámka] Repozitár obsahuje package.json (npm install --prefix $target)"
  }

  if ($foundSkills -eq 0) {
    Write-Host "    [Info] V $name neboli nájdené klasické SKILL.md súbory – skontroluj $target\README.md"
  }
}

Write-Host "`n=== Hotovo ===" -ForegroundColor Cyan
Write-Host "Nainštalované skills v ${SkillsDir}:"
Get-ChildItem -Path $SkillsDir -Directory | Select-Object -ExpandProperty Name