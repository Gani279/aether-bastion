#!/bin/bash
set -e

echo "======================================"
echo " AETHER BASTION - PHASE 6 INSTALLER"
echo "======================================"

python3 <<'PY'
from pathlib import Path

path = Path("src/main.ts")
source = path.read_text()

def replace_once(old: str, new: str, label: str) -> None:
    global source
    count = source.count(old)
    if count != 1:
        raise SystemExit(
            f"Patch stopped: expected one match for {label}, found {count}."
        )
    source = source.replace(old, new, 1)

# 1. Extend the game entities and state.
replace_once(
"""  cooldown: number;
}

interface Enemy {""",
"""  cooldown: number;
  targetMode: 'first' | 'strongest' | 'weakest';
}

interface Enemy {""",
"tower targeting mode"
)

replace_once(
"""  maxShield: number;
  slowTimer: number;
}

interface Particle {""",
"""  maxShield: number;
  slowTimer: number;
  path: { x: number; y: number }[];
  pathIndex: number;
}

interface Particle {""",
"enemy path data"
)

replace_once(
"""  incomeBonus: number;
}

const TILE = 32;""",
"""  incomeBonus: number;
  unlockedResearch: string[];
}

const TILE = 32;""",
"research save state"
)

replace_once(
"""const CORE_X = 27;
const PATH_Y = 9;

const app =""",
"""const CORE_X = 27;
const PATH_Y = 9;

const PORTALS = [
  { x: 1, y: 4 },
  { x: 1, y: PATH_Y },
  { x: 1, y: 14 }
] as const;

const app =""",
"multiple portals"
)

# 2. Render all three portals.
replace_once(
"""      if (x === 1 && y === PATH_Y) terrain = 'void';""",
"""      if (PORTALS.some((portal) => portal.x === x && portal.y === y)) {
        terrain = 'void';
      }""",
"portal terrain"
)

replace_once(
"""        ...(x === 1 && y === PATH_Y ? { structure: 'portal' as const } : {}),""",
"""        ...(PORTALS.some((portal) => portal.x === x && portal.y === y)
          ? { structure: 'portal' as const }
          : {}),""",
"portal structures"
)

replace_once(
"""    incomeBonus: 0
  };
}

state = newGameState();""",
"""    incomeBonus: 0,
    unlockedResearch: []
  };
}

function loadGameState(): GameState | null {
  try {
    const raw = localStorage.getItem('aether-bastion-save');
    if (raw === null) return null;

    const parsed: unknown = JSON.parse(raw);
    if (typeof parsed !== 'object' || parsed === null) return null;

    const envelope = parsed as Record<string, unknown>;
    if (envelope['version'] !== 2) return null;

    const savedState = envelope['state'];
    if (typeof savedState !== 'object' || savedState === null) return null;

    const saved = savedState as Partial<GameState>;

    if (
      typeof saved.credits !== 'number' ||
      typeof saved.wave !== 'number' ||
      typeof saved.coreHealth !== 'number' ||
      typeof saved.maxCoreHealth !== 'number' ||
      !Array.isArray(saved.towers) ||
      !Array.isArray(saved.enemies) ||
      !Array.isArray(saved.projectiles) ||
      !Array.isArray(saved.particles) ||
      !Array.isArray(saved.unlockedResearch)
    ) {
      return null;
    }

    return {
      ...newGameState(),
      ...saved,
      paused: false,
      ended: false
    } as GameState;
  } catch {
    return null;
  }
}

state = loadGameState() ?? newGameState();

for (const researchId of state.unlockedResearch) {
  techTree.markUnlocked(researchId);
}

nextEntityId = Math.max(
  0,
  ...state.towers.map((tower) => tower.id),
  ...state.enemies.map((enemy) => enemy.id)
) + 1;

if (state.waveActive) {
  showToast('Saved combat deployment restored.');
} else if (state.wave > 0 || state.towers.length > 0) {
  showToast('Previous sector deployment restored.');
}""",
"save restoration initialization"
)

# 3. A* pathfinding.
replace_once(
"""function cellIsBuildable(gridX: number, gridY: number): boolean {""",
"""type GridPoint = { x: number; y: number };

function gridKey(point: GridPoint): number {
  return point.y * MAP_WIDTH + point.x;
}

function findPath(
  start: GridPoint,
  goal: GridPoint,
  blockedCell?: GridPoint
): GridPoint[] | null {
  const startKey = gridKey(start);
  const goalKey = gridKey(goal);

  const open: GridPoint[] = [start];
  const cameFrom = new Map<number, number>();
  const gScore = new Map<number, number>([[startKey, 0]]);
  const closed = new Set<number>();

  const heuristic = (point: GridPoint): number =>
    Math.abs(point.x - goal.x) + Math.abs(point.y - goal.y);

  const directions: GridPoint[] = [
    { x: 1, y: 0 },
    { x: -1, y: 0 },
    { x: 0, y: 1 },
    { x: 0, y: -1 }
  ];

  while (open.length > 0) {
    open.sort((a, b) => {
      const scoreA = (gScore.get(gridKey(a)) ?? Infinity) + heuristic(a);
      const scoreB = (gScore.get(gridKey(b)) ?? Infinity) + heuristic(b);
      return scoreA - scoreB;
    });

    const current = open.shift();
    if (current === undefined) break;

    const currentKey = gridKey(current);
    if (currentKey === goalKey) {
      const result: GridPoint[] = [goal];
      let cursor = goalKey;

      while (cursor !== startKey) {
        const parent = cameFrom.get(cursor);
        if (parent === undefined) return null;

        cursor = parent;
        result.unshift({
          x: cursor % MAP_WIDTH,
          y: Math.floor(cursor / MAP_WIDTH)
        });
      }

      return result;
    }

    if (closed.has(currentKey)) continue;
    closed.add(currentKey);

    for (const direction of directions) {
      const next = {
        x: current.x + direction.x,
        y: current.y + direction.y
      };

      if (
        next.x < 0 ||
        next.y < 0 ||
        next.x >= MAP_WIDTH ||
        next.y >= MAP_HEIGHT
      ) continue;

      if (
        blockedCell !== undefined &&
        next.x === blockedCell.x &&
        next.y === blockedCell.y
      ) continue;

      if (next.x === current.x && next.y === current.y) continue;

      const nextKey = gridKey(next);
      if (closed.has(nextKey)) continue;

      const cell = map.cells[nextKey];
      if (cell === undefined) continue;

      // Rock is impassable. Sand remains traversable.
      if (cell.terrain === 'rock' && nextKey !== startKey && nextKey !== goalKey) {
        continue;
      }

      const occupied = state.towers.some((tower) =>
        Math.floor(tower.x / TILE) === next.x &&
        Math.floor(tower.y / TILE) === next.y
      );

      if (occupied && nextKey !== goalKey) continue;

      const movementCost = cell.terrain === 'sand' ? 1.4 : 1;
      const tentative = (gScore.get(currentKey) ?? Infinity) + movementCost;

      if (tentative < (gScore.get(nextKey) ?? Infinity)) {
        cameFrom.set(nextKey, currentKey);
        gScore.set(nextKey, tentative);

        if (!open.some((point) => gridKey(point) === nextKey)) {
          open.push(next);
        }
      }
    }
  }

  return null;
}

function allPortalsHaveRoutes(blockedCell?: GridPoint): boolean {
  const core = { x: CORE_X, y: PATH_Y };

  return PORTALS.every((portal) =>
    findPath(portal, core, blockedCell) !== null
  );
}

function recalculateEnemyPaths(): void {
  const core = { x: CORE_X, y: PATH_Y };

  for (const enemy of state.enemies) {
    const current = {
      x: Math.max(0, Math.min(MAP_WIDTH - 1, Math.floor(enemy.x / TILE))),
      y: Math.max(0, Math.min(MAP_HEIGHT - 1, Math.floor(enemy.y / TILE)))
    };

    const path = findPath(current, core);
    if (path !== null) {
      enemy.path = path;
      enemy.pathIndex = 1;
    }
  }
}

function cellIsBuildable(gridX: number, gridY: number): boolean {""",
"A* pathfinding functions"
)

# 4. Protect routes and prevent building on enemies.
replace_once(
"""  return !state.towers.some((tower) =>
    Math.floor(tower.x / TILE) === gridX &&
    Math.floor(tower.y / TILE) === gridY
  );
}""",
"""  const occupiedByTower = state.towers.some((tower) =>
    Math.floor(tower.x / TILE) === gridX &&
    Math.floor(tower.y / TILE) === gridY
  );

  const occupiedByEnemy = state.enemies.some((enemy) =>
    Math.floor(enemy.x / TILE) === gridX &&
    Math.floor(enemy.y / TILE) === gridY
  );

  if (occupiedByTower || occupiedByEnemy) return false;

  if (!allPortalsHaveRoutes({ x: gridX, y: gridY })) {
    return false;
  }

  return true;
}""",
"route-safe construction"
)

# 5. Give newly built towers a default target mode.
replace_once(
"""    level: 1,
    cooldown: 0
  });""",
"""    level: 1,
    cooldown: 0,
    targetMode: 'first'
  });""",
"tower targeting initialization"
)

replace_once(
"""  state.towersBuilt += 1;
  selectedTowerId = state.towers[state.towers.length - 1]?.id ?? null;""",
"""  state.towersBuilt += 1;
  recalculateEnemyPaths();
  selectedTowerId = state.towers[state.towers.length - 1]?.id ?? null;
  saveGame();""",
"recalculate routes after building"
)

replace_once(
"""  tower.level += 1;
  audio.playBuild();""",
"""  tower.level += 1;
  saveGame();
  audio.playBuild();""",
"save tower upgrades"
)

replace_once(
"""  state.towers.splice(index, 1);
  selectedTowerId = null;""",
"""  state.towers.splice(index, 1);
  recalculateEnemyPaths();
  saveGame();
  selectedTowerId = null;""",
"recalculate routes after selling"
)

# 6. Spawn enemies at different portals and assign A* routes.
replace_once(
"""  state.enemies.push({
    id: nextEntityId++,
    type,
    x: 2 * TILE,
    y: PATH_Y * TILE + TILE / 2 + (Math.random() - 0.5) * 5,""",
"""  const portal = PORTALS[Math.floor(Math.random() * PORTALS.length)] ?? PORTALS[1];
  const path = findPath(portal, { x: CORE_X, y: PATH_Y });

  if (path === null) {
    showToast('Portal route unavailable. Rebuild the sector route.');
    return;
  }

  state.enemies.push({
    id: nextEntityId++,
    type,
    x: portal.x * TILE + TILE / 2,
    y: portal.y * TILE + TILE / 2,""",
"multi-portal enemy spawning"
)

replace_once(
"""    maxShield: shield,
    slowTimer: 0
  });""",
"""    maxShield: shield,
    slowTimer: 0,
    path,
    pathIndex: 1
  });""",
"enemy route initialization"
)

# 7. Make target selection configurable.
replace_once(
"""      selectionElement.textContent = `${option?.name ?? tower.type} · Level ${tower.level}. Upgrade cost: ${Math.floor((option?.cost ?? 80) * tower.level * 0.75)} credits.`;""",
"""      selectionElement.textContent =
        `${option?.name ?? tower.type} · Level ${tower.level}. ` +
        `Target: ${tower.targetMode.toUpperCase()} (press T to cycle). ` +
        `Upgrade cost: ${Math.floor((option?.cost ?? 80) * tower.level * 0.75)} credits.`;""",
"show targeting mode"
)

replace_once(
"""    const target = state.enemies
      .filter((enemy) => Math.hypot(enemy.x - tower.x, enemy.y - tower.y) <= range)
      .sort((a, b) => b.x - a.x)[0];""",
"""    const targets = state.enemies.filter((enemy) =>
      Math.hypot(enemy.x - tower.x, enemy.y - tower.y) <= range
    );

    targets.sort((a, b) => {
      if (tower.targetMode === 'strongest') {
        return b.health + b.shield - (a.health + a.shield);
      }

      if (tower.targetMode === 'weakest') {
        return a.health + a.shield - (b.health + b.shield);
      }

      return b.pathIndex - a.pathIndex;
    });

    const target = targets[0];""",
"tower target priority"
)

# 8. Replace straight-line enemy movement with waypoint navigation.
replace_once(
"""    const slowFactor = enemy.slowTimer > 0 ? 0.48 : 1;
    enemy.x += enemy.speed * slowFactor * dt;

    if (enemy.type === 'healer_drone' && Math.random() < dt * 0.7) {""",
"""    const slowFactor = enemy.slowTimer > 0 ? 0.48 : 1;
    const waypoint = enemy.path[enemy.pathIndex];

    if (waypoint !== undefined) {
      const targetX = waypoint.x * TILE + TILE / 2;
      const targetY = waypoint.y * TILE + TILE / 2;
      const dx = targetX - enemy.x;
      const dy = targetY - enemy.y;
      const distance = Math.hypot(dx, dy);
      const travel = enemy.speed * slowFactor * dt;

      if (distance <= travel + 1) {
        enemy.x = targetX;
        enemy.y = targetY;
        enemy.pathIndex += 1;
      } else if (distance > 0) {
        enemy.x += (dx / distance) * travel;
        enemy.y += (dy / distance) * travel;
      }
    }

    if (enemy.type === 'healer_drone' && Math.random() < dt * 0.7) {""",
"A* waypoint movement"
)

replace_once(
"""    if (enemy.x >= CORE_X * TILE) {
      enemy.health = 0;
      state.coreHealth -= enemy.type === 'sector_boss' ? 110 : 18;
      createExplosion(CORE_X * TILE, enemy.y, '#ff526d', 8);
    }""",
"""    if (enemy.pathIndex >= enemy.path.length) {
      enemy.health = 0;

      const coreX = CORE_X * TILE + TILE / 2;
      const coreY = PATH_Y * TILE + TILE / 2;

      const protectingShields = state.towers.filter((tower) =>
        tower.type === 'shield' &&
        Math.hypot(tower.x - coreX, tower.y - coreY) <= getTowerStats('shield').range
      ).length;

      const damageReduction = Math.min(0.70, protectingShields * 0.35);
      const baseDamage = enemy.type === 'sector_boss' ? 110 : 18;
      const actualDamage = Math.max(1, Math.round(baseDamage * (1 - damageReduction)));

      state.coreHealth -= actualDamage;
      createExplosion(coreX, coreY, '#ff526d', 8);
    }""",
"core damage and shield protection"
)

# 9. Save research progression.
replace_once(
"""  state.credits -= cost;
  techTree.markUnlocked(id);

  if (id === 'damage')""",
"""  state.credits -= cost;
  techTree.markUnlocked(id);

  if (!state.unlockedResearch.includes(id)) {
    state.unlockedResearch.push(id);
  }

  if (id === 'damage')""",
"research persistence"
)

replace_once(
"""  audio.playBuild();
  showToast('Research completed.');
  updateHud();""",
"""  saveGame();
  audio.playBuild();
  showToast('Research completed.');
  updateHud();""",
"save research purchase"
)

# 10. Versioned full-state save.
replace_once(
"""function saveGame(): void {
  try {
    localStorage.setItem('aether-bastion-save', JSON.stringify({
      wave: state.wave,
      credits: state.credits,
      coreHealth: state.coreHealth,
      enemiesDefeated: state.enemiesDefeated,
      towersBuilt: state.towersBuilt
    }));
  } catch {
    showToast('Local save unavailable in this browser.');
  }
}""",
"""function saveGame(): void {
  try {
    localStorage.setItem('aether-bastion-save', JSON.stringify({
      version: 2,
      state
    }));
  } catch {
    showToast('Local save unavailable in this browser.');
  }
}""",
"versioned full-state saving"
)

# Save after wave starts and wave clears.
replace_once(
"""  audio.playWaveStart();

  const button =""",
"""  audio.playWaveStart();
  saveGame();

  const button =""",
"save wave start"
)

replace_once(
"""    state.waveDelay = 1.2;

    showToast(`Wave ${state.wave} cleared. Aether reserves replenished.`);""",
"""    state.waveDelay = 1.2;
    saveGame();

    showToast(`Wave ${state.wave} cleared. Aether reserves replenished.`);""",
"save wave completion"
)

# Target-mode cycling.
replace_once(
"""    case 'escape':
      selectedBuild = null;""",
"""    case 't': {
      const tower = state.towers.find((item) => item.id === selectedTowerId);

      if (tower !== undefined) {
        const modes = ['first', 'strongest', 'weakest'] as const;
        const currentIndex = modes.indexOf(tower.targetMode);
        tower.targetMode = modes[(currentIndex + 1) % modes.length] ?? 'first';
        updateSelection();
        saveGame();
        showToast(`Target priority: ${tower.targetMode.toUpperCase()}`);
      }
      break;
    }
    case 'escape':
      selectedBuild = null;""",
"target mode keyboard shortcut"
)

# Save after restarting so an old deployment is not restored.
replace_once(
"""function restartGame(): void {
  state = newGameState();
  nextEntityId = 1;""",
"""function restartGame(): void {
  state = newGameState();
  localStorage.removeItem('aether-bastion-save');
  nextEntityId = 1;""",
"clear old save on restart"
)

# Persist state after core state changes and construction.
replace_once(
"""  if (state.coreHealth <= 0) {
    state.coreHealth = 0;
    endGame(false);
  }
}""",
"""  if (state.coreHealth <= 0) {
    state.coreHealth = 0;
    endGame(false);
  }
}""",
"core defeat guard"
)

path.write_text(source)
print("Phase 6 gameplay changes applied to src/main.ts.")
PY

echo
echo "Running TypeScript checks..."
npm run typecheck

echo
echo "Running production build..."
npm run build

echo
echo "======================================"
echo " PHASE 6 INSTALLATION COMPLETE"
echo "======================================"
