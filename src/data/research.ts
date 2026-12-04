export type ResearchBranch =
  | 'weapons'
  | 'defence'
  | 'power'
  | 'economy'
  | 'technology';

export type ResearchEffect =
  | 'tower_damage'
  | 'tower_range'
  | 'tower_fire_rate'
  | 'core_health'
  | 'shield_strength'
  | 'power_capacity'
  | 'power_efficiency'
  | 'resource_income'
  | 'starting_resources'
  | 'research_discount'
  | 'projectile_speed'
  | 'repair_rate';

export interface ResearchDefinition {
  readonly id: string;
  readonly name: string;
  readonly description: string;
  readonly branch: ResearchBranch;
  readonly cost: number;
  readonly tier: number;
  readonly prerequisites: readonly string[];
  readonly effect: ResearchEffect;
  readonly bonus: number;
}

export const RESEARCH_DEFINITIONS: readonly ResearchDefinition[] = [
  { id: 'ballistics_1', name: 'Improved Ballistics', description: 'Increase all tower damage.', branch: 'weapons', cost: 100, tier: 1, prerequisites: [], effect: 'tower_damage', bonus: 0.08 },
  { id: 'ballistics_2', name: 'Advanced Ballistics', description: 'Further increase tower damage.', branch: 'weapons', cost: 220, tier: 2, prerequisites: ['ballistics_1'], effect: 'tower_damage', bonus: 0.12 },
  { id: 'targeting_1', name: 'Smart Targeting', description: 'Improve tower targeting range.', branch: 'weapons', cost: 130, tier: 1, prerequisites: [], effect: 'tower_range', bonus: 0.1 },
  { id: 'targeting_2', name: 'Predictive Targeting', description: 'Extend tower range further.', branch: 'weapons', cost: 260, tier: 2, prerequisites: ['targeting_1'], effect: 'tower_range', bonus: 0.12 },
  { id: 'rapid_fire', name: 'Rapid Cycling', description: 'Increase tower attack speed.', branch: 'weapons', cost: 180, tier: 2, prerequisites: ['ballistics_1'], effect: 'tower_fire_rate', bonus: 0.1 },
  { id: 'projectile_drive', name: 'Magnetic Acceleration', description: 'Increase projectile velocity.', branch: 'weapons', cost: 150, tier: 1, prerequisites: [], effect: 'projectile_speed', bonus: 0.18 },
  { id: 'reinforced_core_1', name: 'Core Reinforcement', description: 'Increase core maximum health.', branch: 'defence', cost: 100, tier: 1, prerequisites: [], effect: 'core_health', bonus: 0.12 },
  { id: 'reinforced_core_2', name: 'Core Plating', description: 'Further increase core maximum health.', branch: 'defence', cost: 240, tier: 2, prerequisites: ['reinforced_core_1'], effect: 'core_health', bonus: 0.18 },
  { id: 'shield_matrix_1', name: 'Shield Matrix', description: 'Improve defensive shield strength.', branch: 'defence', cost: 160, tier: 1, prerequisites: [], effect: 'shield_strength', bonus: 0.12 },
  { id: 'shield_matrix_2', name: 'Adaptive Shielding', description: 'Improve shield strength again.', branch: 'defence', cost: 300, tier: 2, prerequisites: ['shield_matrix_1'], effect: 'shield_strength', bonus: 0.18 },
  { id: 'automated_repairs', name: 'Automated Repairs', description: 'Increase friendly structure repair rate.', branch: 'defence', cost: 190, tier: 2, prerequisites: ['reinforced_core_1'], effect: 'repair_rate', bonus: 0.2 },
  { id: 'power_cells_1', name: 'Expanded Power Cells', description: 'Increase available power capacity.', branch: 'power', cost: 120, tier: 1, prerequisites: [], effect: 'power_capacity', bonus: 2 },
  { id: 'power_cells_2', name: 'High-Density Cells', description: 'Increase power capacity further.', branch: 'power', cost: 260, tier: 2, prerequisites: ['power_cells_1'], effect: 'power_capacity', bonus: 3 },
  { id: 'efficient_relays', name: 'Efficient Relays', description: 'Reduce power consumption across the network.', branch: 'power', cost: 210, tier: 2, prerequisites: ['power_cells_1'], effect: 'power_efficiency', bonus: 0.12 },
  { id: 'resource_scanners', name: 'Resource Scanners', description: 'Increase passive resource income.', branch: 'economy', cost: 130, tier: 1, prerequisites: [], effect: 'resource_income', bonus: 0.12 },
  { id: 'deep_mining', name: 'Deep Mining', description: 'Improve resource extraction efficiency.', branch: 'economy', cost: 250, tier: 2, prerequisites: ['resource_scanners'], effect: 'resource_income', bonus: 0.18 },
  { id: 'supply_cache', name: 'Emergency Supply Cache', description: 'Start each sector with additional resources.', branch: 'economy', cost: 180, tier: 1, prerequisites: [], effect: 'starting_resources', bonus: 75 },
  { id: 'research_protocols', name: 'Research Protocols', description: 'Reduce future research costs.', branch: 'technology', cost: 200, tier: 2, prerequisites: [], effect: 'research_discount', bonus: 0.1 },
  { id: 'advanced_protocols', name: 'Advanced Protocols', description: 'Further reduce research costs.', branch: 'technology', cost: 350, tier: 3, prerequisites: ['research_protocols'], effect: 'research_discount', bonus: 0.1 },
  { id: 'quantum_computing', name: 'Quantum Computing', description: 'Unlock advanced tactical calculations.', branch: 'technology', cost: 300, tier: 3, prerequisites: ['research_protocols', 'targeting_2'], effect: 'tower_fire_rate', bonus: 0.08 }
];

export function getResearchDefinition(id: string): ResearchDefinition | undefined {
  return RESEARCH_DEFINITIONS.find((item) => item.id === id);
}

export function getResearchByBranch(branch: ResearchBranch): readonly ResearchDefinition[] {
  return RESEARCH_DEFINITIONS.filter((item) => item.branch === branch);
}

export function canUnlockResearch(
  id: string,
  unlockedResearch: ReadonlySet<string>
): boolean {
  const research = getResearchDefinition(id);
  if (!research || unlockedResearch.has(id)) return false;
  return research.prerequisites.every((prerequisite) => unlockedResearch.has(prerequisite));
}

export function getResearchCost(id: string, discount: number): number {
  const research = getResearchDefinition(id);
  if (!research) return 0;
  const safeDiscount = Math.max(0, Math.min(0.8, discount));
  return Math.ceil(research.cost * (1 - safeDiscount));
}
