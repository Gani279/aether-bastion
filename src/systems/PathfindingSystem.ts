export interface PathGridPoint {
  readonly x: number;
  readonly y: number;
}

export interface PathfindingOptions {
  readonly allowDiagonal?: boolean;
  readonly maxVisitedNodes?: number;
}

interface SearchNode {
  readonly x: number;
  readonly y: number;
  readonly g: number;
  readonly h: number;
  readonly f: number;
  readonly parent: string | null;
}

export type WalkabilityCheck = (x: number, y: number) => boolean;
export type MovementCostCheck = (x: number, y: number) => number;

export class PathfindingSystem {
  private readonly width: number;
  private readonly height: number;
  private readonly isWalkable: WalkabilityCheck;
  private readonly getMovementCost: MovementCostCheck;

  private readonly directions: readonly PathGridPoint[] = [
    { x: 0, y: -1 },
    { x: 1, y: 0 },
    { x: 0, y: 1 },
    { x: -1, y: 0 },
    { x: 1, y: -1 },
    { x: 1, y: 1 },
    { x: -1, y: 1 },
    { x: -1, y: -1 }
  ];

  constructor(
    width: number,
    height: number,
    isWalkable: WalkabilityCheck,
    getMovementCost: MovementCostCheck = () => 1
  ) {
    this.width = width;
    this.height = height;
    this.isWalkable = isWalkable;
    this.getMovementCost = getMovementCost;
  }

  private key(x: number, y: number): string {
    return `${x},${y}`;
  }

  private heuristic(
    x: number,
    y: number,
    goal: PathGridPoint,
    diagonal: boolean
  ): number {
    const dx = Math.abs(goal.x - x);
    const dy = Math.abs(goal.y - y);

    return diagonal
      ? Math.max(dx, dy) + (Math.SQRT2 - 1) * Math.min(dx, dy)
      : dx + dy;
  }

  private isInside(x: number, y: number): boolean {
    return x >= 0 && y >= 0 && x < this.width && y < this.height;
  }

  findPath(
    start: PathGridPoint,
    goal: PathGridPoint,
    options: PathfindingOptions = {}
  ): PathGridPoint[] {
    if (!this.isInside(start.x, start.y) || !this.isInside(goal.x, goal.y)) {
      return [];
    }

    if (start.x === goal.x && start.y === goal.y) {
      return [{ x: start.x, y: start.y }];
    }

    if (!this.isWalkable(goal.x, goal.y)) {
      return [];
    }

    const allowDiagonal = options.allowDiagonal ?? false;
    const maxVisitedNodes = options.maxVisitedNodes ?? this.width * this.height;

    const open: SearchNode[] = [];
    const bestCosts = new Map<string, number>();
    const nodes = new Map<string, SearchNode>();
    const closed = new Set<string>();

    const startKey = this.key(start.x, start.y);
    const startH = this.heuristic(start.x, start.y, goal, allowDiagonal);

    const startNode: SearchNode = {
      x: start.x,
      y: start.y,
      g: 0,
      h: startH,
      f: startH,
      parent: null
    };

    open.push(startNode);
    nodes.set(startKey, startNode);
    bestCosts.set(startKey, 0);

    let visited = 0;

    while (open.length > 0 && visited < maxVisitedNodes) {
      let bestIndex = 0;

      for (let index = 1; index < open.length; index += 1) {
        const candidate = open[index];
        const currentBest = open[bestIndex];

        if (
          candidate &&
          currentBest &&
          (candidate.f < currentBest.f ||
            (candidate.f === currentBest.f && candidate.h < currentBest.h))
        ) {
          bestIndex = index;
        }
      }

      const current = open.splice(bestIndex, 1)[0];
      if (!current) break;

      const currentKey = this.key(current.x, current.y);

      if (closed.has(currentKey)) continue;

      closed.add(currentKey);
      visited += 1;

      if (current.x === goal.x && current.y === goal.y) {
        return this.reconstructPath(current, nodes);
      }

      const availableDirections = allowDiagonal
        ? this.directions
        : this.directions.slice(0, 4);

      for (const direction of availableDirections) {
        const nextX = current.x + direction.x;
        const nextY = current.y + direction.y;
        const nextKey = this.key(nextX, nextY);

        if (
          !this.isInside(nextX, nextY) ||
          closed.has(nextKey) ||
          !this.isWalkable(nextX, nextY)
        ) {
          continue;
        }

        const isDiagonal = direction.x !== 0 && direction.y !== 0;

        if (isDiagonal) {
          const horizontalOpen = this.isWalkable(nextX, current.y);
          const verticalOpen = this.isWalkable(current.x, nextY);

          if (!horizontalOpen || !verticalOpen) continue;
        }

        const terrainCost = Math.max(0.1, this.getMovementCost(nextX, nextY));
        const stepCost = (isDiagonal ? Math.SQRT2 : 1) * terrainCost;
        const tentativeG = current.g + stepCost;
        const previousBest = bestCosts.get(nextKey);

        if (previousBest !== undefined && tentativeG >= previousBest) {
          continue;
        }

        const h = this.heuristic(nextX, nextY, goal, allowDiagonal);

        const nextNode: SearchNode = {
          x: nextX,
          y: nextY,
          g: tentativeG,
          h,
          f: tentativeG + h,
          parent: currentKey
        };

        bestCosts.set(nextKey, tentativeG);
        nodes.set(nextKey, nextNode);
        open.push(nextNode);
      }
    }

    return [];
  }

  private reconstructPath(
    goalNode: SearchNode,
    nodes: ReadonlyMap<string, SearchNode>
  ): PathGridPoint[] {
    const path: PathGridPoint[] = [];
    let current: SearchNode | undefined = goalNode;

    while (current) {
      path.push({ x: current.x, y: current.y });

      if (!current.parent) break;

      current = nodes.get(current.parent);
    }

    return path.reverse();
  }

  findNearestReachable(
    start: PathGridPoint,
    targets: readonly PathGridPoint[]
  ): PathGridPoint | null {
    let bestTarget: PathGridPoint | null = null;
    let shortestLength = Number.POSITIVE_INFINITY;

    for (const target of targets) {
      const path = this.findPath(start, target);

      if (path.length > 0 && path.length < shortestLength) {
        bestTarget = target;
        shortestLength = path.length;
      }
    }

    return bestTarget;
  }
}
