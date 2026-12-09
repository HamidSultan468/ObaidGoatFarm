import { DashboardWidgetSize } from '@prisma/client';
import { IsBoolean, IsEnum, IsIn, IsInt, Min } from 'class-validator';
import { WIDGET_IDS } from '../dashboard-widgets.config.js';

export class LayoutItemDto {
  @IsIn(WIDGET_IDS)
  widgetId!: string;

  @IsInt()
  @Min(0)
  positionOrder!: number;

  /// 0 or 1 — a 2-column layout on desktop; the client collapses to a single column on narrow screens, ordered by (column, positionOrder).
  @IsInt()
  @Min(0)
  column!: number;

  @IsEnum(DashboardWidgetSize)
  size!: DashboardWidgetSize;

  @IsBoolean()
  isVisible!: boolean;
}
