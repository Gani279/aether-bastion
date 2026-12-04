export interface PowerRelayNode {
  readonly id: string;
  readonly x: number;
  readonly y: number;
  readonly radius: number;
  readonly active: boolean;
  readonly capacity: number;
}

export interface PowerConsumerNode {
  readonly id: string;
  readonly x: number;
  readonly y: number;
  readonly demand: number;
  readonly priority: number;
  readonly active: boolean;
}

export interface PowerAllocation {
  readonly consumerId: string;
  readonly powered: boolean;
  readonly suppliedBy: string | null;
  readonly allocatedPower: number;
}

export interface PowerGridResult {
  readonly totalCapacity: number;
  readonly totalDemand: number;
  readonly totalAllocated: number;
  readonly unusedCapacity: number;
  readonly allocations: readonly PowerAllocation[];
}

function distance(
  first: { readonly x: number; readonly y: number },
  second: { readonly x: number; readonly y: number }
): number {
  return Math.hypot(first.x - second.x, first.y - second.y);
}

export class PowerGridSystem {
  calculate(
    relays: readonly PowerRelayNode[],
    consumers: readonly PowerConsumerNode[]
  ): PowerGridResult {
    const activeRelays = relays.filter((relay) => relay.active);
    const relayCapacity = new Map<string, number>();

    for (const relay of activeRelays) {
      relayCapacity.set(relay.id, Math.max(0, relay.capacity));
    }

    const orderedConsumers = [...consumers]
      .filter((consumer) => consumer.active)
      .sort((a, b) => b.priority - a.priority);

    const allocations: PowerAllocation[] = [];
    let totalDemand = 0;
    let totalAllocated = 0;

    for (const consumer of orderedConsumers) {
      const demand = Math.max(0, consumer.demand);
      totalDemand += demand;

      const nearbyRelays = activeRelays
        .filter((relay) =>
          distance(relay, consumer) <= Math.max(0, relay.radius)
        )
        .sort((a, b) => distance(a, consumer) - distance(b, consumer));

      let selectedRelay: PowerRelayNode | undefined;

      for (const relay of nearbyRelays) {
        const remaining = relayCapacity.get(relay.id) ?? 0;

        if (remaining >= demand) {
          selectedRelay = relay;
          break;
        }
      }

      if (!selectedRelay) {
        allocations.push({
          consumerId: consumer.id,
          powered: demand === 0,
          suppliedBy: null,
          allocatedPower: 0
        });
        continue;
      }

      const remaining = relayCapacity.get(selectedRelay.id) ?? 0;
      relayCapacity.set(selectedRelay.id, remaining - demand);
      totalAllocated += demand;

      allocations.push({
        consumerId: consumer.id,
        powered: true,
        suppliedBy: selectedRelay.id,
        allocatedPower: demand
      });
    }

    const totalCapacity = activeRelays.reduce(
      (total, relay) => total + Math.max(0, relay.capacity),
      0
    );

    return {
      totalCapacity,
      totalDemand,
      totalAllocated,
      unusedCapacity: Math.max(0, totalCapacity - totalAllocated),
      allocations
    };
  }

  isCovered(
    position: { readonly x: number; readonly y: number },
    relays: readonly PowerRelayNode[]
  ): boolean {
    return relays.some(
      (relay) =>
        relay.active &&
        distance(position, relay) <= Math.max(0, relay.radius)
    );
  }
}
