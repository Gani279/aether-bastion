export interface EconomySnapshot {
  readonly balance: number;
  readonly lifetimeEarned: number;
  readonly lifetimeSpent: number;
  readonly incomePerSecond: number;
}

export interface EconomyTransaction {
  readonly success: boolean;
  readonly amount: number;
  readonly balance: number;
  readonly reason: string;
}

export class EconomySystem {
  private balance: number;
  private lifetimeEarned = 0;
  private lifetimeSpent = 0;
  private incomePerSecond: number;
  private incomeAccumulator = 0;

  constructor(initialBalance = 250, incomePerSecond = 0) {
    this.balance = Math.max(0, initialBalance);
    this.incomePerSecond = Math.max(0, incomePerSecond);
  }

  earn(amount: number, reason = 'Reward'): EconomyTransaction {
    const safeAmount = Math.max(0, Math.floor(amount));

    if (safeAmount <= 0) {
      return {
        success: false,
        amount: 0,
        balance: this.balance,
        reason: 'Invalid reward amount'
      };
    }

    this.balance += safeAmount;
    this.lifetimeEarned += safeAmount;

    return {
      success: true,
      amount: safeAmount,
      balance: this.balance,
      reason
    };
  }

  spend(amount: number, reason = 'Purchase'): EconomyTransaction {
    const safeAmount = Math.max(0, Math.floor(amount));

    if (safeAmount <= 0) {
      return {
        success: false,
        amount: 0,
        balance: this.balance,
        reason: 'Invalid purchase amount'
      };
    }

    if (safeAmount > this.balance) {
      return {
        success: false,
        amount: 0,
        balance: this.balance,
        reason: 'Insufficient resources'
      };
    }

    this.balance -= safeAmount;
    this.lifetimeSpent += safeAmount;

    return {
      success: true,
      amount: safeAmount,
      balance: this.balance,
      reason
    };
  }

  update(deltaSeconds: number): number {
    const delta = Math.max(0, Math.min(deltaSeconds, 1));
    this.incomeAccumulator += this.incomePerSecond * delta;

    const wholeIncome = Math.floor(this.incomeAccumulator);

    if (wholeIncome > 0) {
      this.incomeAccumulator -= wholeIncome;
      this.earn(wholeIncome, 'Passive income');
    }

    return wholeIncome;
  }

  setIncomePerSecond(value: number): void {
    this.incomePerSecond = Math.max(0, value);
  }

  addIncomeBonus(amount: number): void {
    this.incomePerSecond = Math.max(0, this.incomePerSecond + amount);
  }

  canAfford(amount: number): boolean {
    return Number.isFinite(amount) && amount >= 0 && this.balance >= amount;
  }

  getBalance(): number {
    return this.balance;
  }

  getSnapshot(): EconomySnapshot {
    return {
      balance: this.balance,
      lifetimeEarned: this.lifetimeEarned,
      lifetimeSpent: this.lifetimeSpent,
      incomePerSecond: this.incomePerSecond
    };
  }

  restore(snapshot: EconomySnapshot): void {
    this.balance = Math.max(0, snapshot.balance);
    this.lifetimeEarned = Math.max(0, snapshot.lifetimeEarned);
    this.lifetimeSpent = Math.max(0, snapshot.lifetimeSpent);
    this.incomePerSecond = Math.max(0, snapshot.incomePerSecond);
    this.incomeAccumulator = 0;
  }

  reset(initialBalance = 250): void {
    this.balance = Math.max(0, initialBalance);
    this.lifetimeEarned = 0;
    this.lifetimeSpent = 0;
    this.incomeAccumulator = 0;
  }
}
