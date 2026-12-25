import Decimal from 'decimal.js';

Decimal.set({ precision: 28, rounding: Decimal.ROUND_HALF_EVEN });

export class Money {
  public readonly amount: Decimal;
  public readonly currency: string;

  public constructor(amount: Decimal.Value, currency: string) {
    const normalizedCurrency = currency.trim().toUpperCase();
    if (!/^[A-Z]{3}$/.test(normalizedCurrency)) {
      throw new Error('Currency must be a three-letter ISO 4217 code');
    }
    this.amount = new Decimal(amount);
    this.currency = normalizedCurrency;
  }

  public add(other: Money): Money {
    this.assertSameCurrency(other);
    return new Money(this.amount.plus(other.amount), this.currency);
  }

  public subtract(other: Money): Money {
    this.assertSameCurrency(other);
    return new Money(this.amount.minus(other.amount), this.currency);
  }

  public toJSON(): { amount: string; currency: string } {
    return { amount: this.amount.toFixed(2), currency: this.currency };
  }

  private assertSameCurrency(other: Money): void {
    if (this.currency !== other.currency) {
      throw new Error('Cannot combine amounts with different currencies');
    }
  }
}

export type FreshnessStatus = 'fresh' | 'stale' | 'partial' | 'unavailable';

export function freshnessFor(lastSuccessfulSyncAt: Date | undefined, now: Date = new Date()): FreshnessStatus {
  if (!lastSuccessfulSyncAt) return 'unavailable';
  const ageHours = (now.getTime() - lastSuccessfulSyncAt.getTime()) / 3_600_000;
  return ageHours > 36 ? 'stale' : 'fresh';
}

export class CalendarMonth {
  public readonly value: string;

  public constructor(value: string) {
    if (!/^\d{4}-(0[1-9]|1[0-2])$/.test(value)) {
      throw new Error('Calendar month must use YYYY-MM');
    }
    this.value = value;
  }

  public range(timeZone = 'America/Sao_Paulo'): { start: string; end: string; timeZone: string } {
    const [yearPart, monthPart] = this.value.split('-');
    const year = Number(yearPart);
    const month = Number(monthPart);
    const nextYear = month === 12 ? year + 1 : year;
    const nextMonth = month === 12 ? 1 : month + 1;
    return {
      start: `${year}-${String(month).padStart(2, '0')}-01T00:00:00`,
      end: `${nextYear}-${String(nextMonth).padStart(2, '0')}-01T00:00:00`,
      timeZone,
    };
  }
}
