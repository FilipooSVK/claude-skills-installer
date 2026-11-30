#!/usr/bin/env bash
set -euo pipefail

# Zoznam repozitárov na inštaláciu / aktualizáciu
REPOS=(
  "https://github.com/Graphify-Labs/graphify-claude-plugin"
  "https://github.com/dietrichgebert/ponytail"
  "https://github.com/addyosmani/agent-skills"
  "https://github.com/chaseai-yt/claudex-loop"
  "https://github.com/aiwithremy/claude-skills-llm-council"
)

BASE_DIR="$HOME/.claude/repos"
SKILLS_DIR="$HOME/.claude/skills"

mkdir -p "$BASE_DIR" "$SKILLS_DIR"

echo "=== Začínam inštaláciu repozitárov pre Claude ==="

for url in "${REPOS[@]}"; do
  name=$(basename "$url" .git)
  target="$BASE_DIR/$name"

  echo ""
  echo "--> Spracovávam: $name"

  # 1. Klonovanie alebo aktualizácia repozitára
  if [ -d "$target/.git" ]; then
    echo "    Aktualizujem existujúci repozitár..."
    git -C "$target" pull --quiet
  else
    echo "    Klonujem repozitár do $target..."
    git clone --quiet "$url" "$target"
  fi

  # 2. Ak ide o Claude plugin (obsahuje plugin.json alebo marketplace.json)
  if [ -f "$target/.claude-plugin/plugin.json" ] || [ -f "$target/plugin.json" ]; then
    echo "    Detegovaný Claude plugin."
    if command -v claude >/dev/null 2>&1; then
      claude plugin install "$target" || echo "    [Info] Ak automatická registrácia zlyhala, pridaj plugin v Claude cez: /plugin install $target"
    else
      echo "    [Info] Claude CLI nie je v PATH. Plugin je pripravený v: $target"
    fi
  fi

  # 3. Hľadanie a prepojenie všetkých SKILL.md súborov do ~/.claude/skills/
  found_skills=0
  while IFS= read -r skill_file; do
    skill_dir=$(dirname "$skill_file")
    skill_name=$(basename "$skill_dir")
    
    # Ak je SKILL.md priamo v koreni repozitára, použije sa názov repozitára
    if [ "$skill_dir" = "$target" ]; then
      skill_name="$name"
    fi

    dest="$SKILLS_DIR/$skill_name"
    rm -rf "$dest"
    cp -r "$skill_dir" "$dest"
    echo "    + Nainštalovaný skill: $skill_name"
    found_skills=$((found_skills + 1))
  done < <(find "$target" -maxdepth 4 -name "SKILL.md")

  # 4. Kontrola závislostí (Python / Node), ak ich skripty vyžadujú
  if [ -f "$target/requirements.txt" ]; then
    echo "    [Poznámka] Repozitár obsahuje requirements.txt (ak potrebuje Python balíky, spusti: pip3 install -r $target/requirements.txt)"
  fi
  if [ -f "$target/package.json" ]; then
    echo "    [Poznámka] Repozitár obsahuje package.json (ak ide o Node nástroj/MCP, spusti: npm install --prefix $target)"
  fi

  if [ "$found_skills" -eq 0 ]; then
    echo "    [Info] V $name neboli nájdené klasické SKILL.md súbory – skontroluj $target/README.md pre špecifické spustenie."
  fi
done

echo ""
echo "=== Hotovo ==="
echo "Nainštalované skills v $SKILLS_DIR:"
ls -1 "$SKILLS_DIR"
