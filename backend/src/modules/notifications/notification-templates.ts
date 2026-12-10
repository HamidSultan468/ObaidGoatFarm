/**
 * The machine-readable form of every system-generated notification. The
 * backend stores a template key and its parameters next to the English
 * title/body; the app turns that pair into text in the viewer's own language
 * (English or Urdu), so a notification is never stuck in one language.
 *
 * Parameter values are plain strings/numbers: names and descriptions are the
 * user's own data and are passed through untranslated, dates are ISO days
 * (`2026-11-17`), enums are the raw server values (`VACCINATION`), and money is
 * a decimal string. The Flutter side (`notification_texts.dart`) must handle
 * every key below — add a key here only together with its translations there.
 */
export const NOTIFICATION_TEMPLATES = {
  /** { type: HealthRecordType, animal: string, description: string, date: ISO day } */
  healthDue: 'health_due',
  healthOverdue: 'health_overdue',
  /** { dam: string, date: ISO day } */
  kiddingSoon: 'kidding_soon',
  kiddingOverdue: 'kidding_overdue',
  /** { parcel: string, date: ISO day } */
  leaseSoon: 'lease_soon',
  leaseEnded: 'lease_ended',
  /** { task: string, assignee: string, date: ISO day } */
  taskOverdue: 'task_overdue',
  /** { contact: string, date: ISO day } */
  deliveryLate: 'delivery_late',
  /** { entryType: JournalEntryType, memo: string ('' when none) } */
  approvalPending: 'approval_pending',
  /** { task: string, date: ISO day, priority: TaskPriority } */
  taskAssigned: 'task_assigned',
  /** { assignee: string, task: string } */
  taskDone: 'task_done',
  /** { kind: 'customer' | 'supplier', name: string } */
  contactAdded: 'contact_added',
  /** { name: string, amount: decimal string } */
  paymentReceived: 'payment_received',
  /** { workspace: string, date: ISO day } */
  backupRestored: 'backup_restored',
  /** { failed: number of destinations that did not get the copy, total: number of active destinations } */
  backupCopyFailed: 'backup_copy_failed',
} as const;

export interface NotificationTemplate {
  key: (typeof NOTIFICATION_TEMPLATES)[keyof typeof NOTIFICATION_TEMPLATES];
  params: Record<string, string | number>;
}
