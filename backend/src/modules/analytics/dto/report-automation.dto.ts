import { ArrayMaxSize, IsArray, IsBoolean, IsDateString, IsIn, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { RANGE_KINDS, REPORT_ACCESS, REPORT_FORMATS, type RangeKind, type ReportFormat, type ScheduleFrequency } from '../report-automation.util.js';

const REPORTS = Object.keys(REPORT_ACCESS);
const FREQUENCIES: ScheduleFrequency[] = ['DAILY', 'WEEKLY', 'MONTHLY'];
const TIME = /^([01]\d|2[0-3]):[0-5]\d$/;

export class CreateReportScheduleDto {
  @IsIn(REPORTS)
  reportType!: string;

  @IsIn(FREQUENCIES)
  frequency!: ScheduleFrequency;

  /** Server-local time of day, "HH:mm". */
  @Matches(TIME, { message: 'timeOfDay must be HH:mm' })
  timeOfDay!: string;

  @IsIn(REPORT_FORMATS)
  format!: ReportFormat;

  @IsOptional()
  @IsIn(['en', 'ur'])
  lang?: string;
}

export class UpdateReportScheduleDto {
  @IsOptional()
  @IsIn(FREQUENCIES)
  frequency?: ScheduleFrequency;

  @IsOptional()
  @Matches(TIME, { message: 'timeOfDay must be HH:mm' })
  timeOfDay?: string;

  @IsOptional()
  @IsIn(REPORT_FORMATS)
  format?: ReportFormat;

  @IsOptional()
  @IsIn(['en', 'ur'])
  lang?: string;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class CreateExportTemplateDto {
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  name!: string;

  @IsIn(REPORTS)
  reportType!: string;

  /** Column keys to include; empty or missing = every column. */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(50)
  @IsString({ each: true })
  @MaxLength(60, { each: true })
  columns?: string[];

  @IsIn(RANGE_KINDS)
  rangeKind!: RangeKind;

  @IsOptional()
  @IsDateString()
  rangeFrom?: string;

  @IsOptional()
  @IsDateString()
  rangeTo?: string;

  @IsIn(REPORT_FORMATS)
  format!: ReportFormat;
}
