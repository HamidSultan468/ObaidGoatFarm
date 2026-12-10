import { BadRequestException } from '@nestjs/common';
import { Money } from '../../common/money/money.js';
import type { PostLineInput } from '../accounting/ledger/ledger.service.js';

/** Accounts a land deal posts to (ensured on first use, see LandDealsService). */
export interface DealAccounts {
  /** Where the money moves: a CASH or BANK account chosen on the form. */
  payment: string;
  land: string;
  payable: string;
  receivable: string;
  gain: string;
  loss: string;
  leaseIncome: string;
  leaseExpense: string;
}

/** System accounts the land templates use, created on first use if missing. */
export const LAND_DEAL_ACCOUNTS = {
  land: { code: '1510', name: 'Land', type: 'ASSET', kind: 'GENERAL' },
  gain: { code: '4510', name: 'Gain on Sale of Land', type: 'INCOME', kind: 'GENERAL' },
  loss: { code: '5510', name: 'Loss on Sale of Land', type: 'EXPENSE', kind: 'GENERAL' },
  leaseIncome: { code: '4520', name: 'Land Lease Income', type: 'INCOME', kind: 'GENERAL' },
  leaseExpense: { code: '5520', name: 'Land Lease Expense', type: 'EXPENSE', kind: 'GENERAL' },
} as const;

const line = (accountId: string, amount: Money): PostLineInput => ({ accountId, amount: amount.toFixed(4) });

/** The amount paid now must be between 0 and the full price; the rest stays owed. */
export function splitPayment(price: string, paidNow?: string) {
  const total = Money.from(price);
  if (total.isZero() || total.isNegative()) throw new BadRequestException('price must be greater than zero');
  const now = paidNow === undefined ? total : Money.from(paidNow);
  if (now.isNegative() || now.compareTo(total) > 0) throw new BadRequestException('paidNow must be between 0 and the price');
  return { total, now, owed: total.subtract(now) };
}

/** Buying land: Dr Land (asset, full price); Cr cash/bank (paid now); Cr Accounts Payable (still owed). */
export function buyLines(price: string, paidNow: string | undefined, a: DealAccounts): PostLineInput[] {
  const { total, now, owed } = splitPayment(price, paidNow);
  return [
    line(a.land, total),
    ...(now.isZero() ? [] : [line(a.payment, now.negate())]),
    ...(owed.isZero() ? [] : [line(a.payable, owed.negate())]),
  ];
}

/**
 * Selling land: Dr cash/bank (received now) and Accounts Receivable (still
 * owed); Cr Land at its cost (what was booked when it was bought); the
 * difference is a gain (Cr) or a loss (Dr).
 */
export function sellLines(price: string, receivedNow: string | undefined, costBasis: Money, a: DealAccounts): PostLineInput[] {
  const { total, now, owed } = splitPayment(price, receivedNow);
  const difference = total.subtract(costBasis);
  return [
    ...(now.isZero() ? [] : [line(a.payment, now)]),
    ...(owed.isZero() ? [] : [line(a.receivable, owed)]),
    ...(costBasis.isZero() ? [] : [line(a.land, costBasis.negate())]),
    ...(difference.isZero() ? [] : difference.isNegative() ? [line(a.loss, difference.negate())] : [line(a.gain, difference.negate())]),
  ];
}

/**
 * Lease rent for the period. Leasing out (we receive): Dr cash/bank and
 * Accounts Receivable, Cr Land Lease Income. Leasing in (we pay): Dr Land
 * Lease Expense, Cr cash/bank and Accounts Payable.
 */
export function leaseLines(direction: 'IN' | 'OUT', rent: string, paidNow: string | undefined, a: DealAccounts): PostLineInput[] {
  const { total, now, owed } = splitPayment(rent, paidNow);
  if (direction === 'OUT') {
    return [
      ...(now.isZero() ? [] : [line(a.payment, now)]),
      ...(owed.isZero() ? [] : [line(a.receivable, owed)]),
      line(a.leaseIncome, total.negate()),
    ];
  }
  return [
    line(a.leaseExpense, total),
    ...(now.isZero() ? [] : [line(a.payment, now.negate())]),
    ...(owed.isZero() ? [] : [line(a.payable, owed.negate())]),
  ];
}
