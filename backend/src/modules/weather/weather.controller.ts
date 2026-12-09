import { Body, Controller, Delete, Get, Param, Put, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { SetLocationDto } from './dto/set-location.dto.js';
import { WeatherService } from './weather.service.js';

/** Live weather for the dashboard's Weather Forecast card (Open-Meteo, 2026-11-07). */
@Controller('workspaces/:workspaceId/weather')
@UseGuards(WorkspaceGuard)
export class WeatherController {
  constructor(private readonly weather: WeatherService) {}

  @Get()
  getForecast(@Param('workspaceId') workspaceId: string) {
    return this.weather.getForecast(workspaceId);
  }

  @Put('location')
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('weather.setLocation')
  setLocation(@Param('workspaceId') workspaceId: string, @Body() dto: SetLocationDto) {
    return this.weather.setLocation(workspaceId, dto.location);
  }

  @Delete('location')
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('weather.clearLocation')
  async clearLocation(@Param('workspaceId') workspaceId: string) {
    await this.weather.clearLocation(workspaceId);
  }
}
