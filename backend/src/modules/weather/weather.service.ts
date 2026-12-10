import { BadRequestException, Injectable, NotFoundException, ServiceUnavailableException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';

const TIMEOUT_MS = 8000;

/** Open-Meteo WMO weather codes, collapsed to the handful a farm dashboard needs. */
const WEATHER_CODE_LABELS: Record<number, string> = {
  0: 'Clear',
  1: 'Mostly clear',
  2: 'Partly cloudy',
  3: 'Overcast',
  45: 'Fog',
  48: 'Fog',
  51: 'Light drizzle',
  53: 'Drizzle',
  55: 'Dense drizzle',
  61: 'Light rain',
  63: 'Rain',
  65: 'Heavy rain',
  71: 'Light snow',
  73: 'Snow',
  75: 'Heavy snow',
  80: 'Rain showers',
  81: 'Rain showers',
  82: 'Violent showers',
  95: 'Thunderstorm',
  96: 'Thunderstorm with hail',
  99: 'Thunderstorm with hail',
};
const conditionLabel = (code: number) => WEATHER_CODE_LABELS[code] ?? 'Unknown';

/**
 * Live weather for the dashboard's Weather Forecast card — Open-Meteo,
 * which needs no API key (CLAUDE.md §2: never a mock/placeholder feature;
 * this is genuinely live data, not fabricated). A workspace's location is
 * geocoded once when set (also via Open-Meteo, free) and the resolved
 * lat/lon cached on the Workspace row so every later forecast fetch skips
 * geocoding.
 */
@Injectable()
export class WeatherService {
  constructor(private readonly prisma: PrismaService) {}

  /** A network failure or timeout is an unavailable upstream (503 with a clear message), not a server bug (500). */
  private async fetchUpstream(url: string): Promise<Response> {
    try {
      return await fetch(url, { signal: AbortSignal.timeout(TIMEOUT_MS) });
    } catch {
      throw new ServiceUnavailableException('The weather service could not be reached. Check the internet connection and try again.');
    }
  }

  async setLocation(workspaceId: string, location: string) {
    const geocode = await this.fetchUpstream(`https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(location)}&count=1`);
    if (!geocode.ok) {
      throw new BadRequestException('Could not look up that location right now. Try again shortly.');
    }
    const data = (await geocode.json()) as { results?: { name: string; country?: string; latitude: number; longitude: number }[] };
    const match = data.results?.[0];
    if (!match) {
      throw new BadRequestException(`No location found matching "${location}"`);
    }
    const resolvedName = match.country ? `${match.name}, ${match.country}` : match.name;
    await this.prisma.workspace.update({
      where: { id: workspaceId },
      data: { weatherLocation: resolvedName, weatherLatitude: match.latitude, weatherLongitude: match.longitude },
    });
    return this.getForecast(workspaceId);
  }

  async clearLocation(workspaceId: string) {
    await this.prisma.workspace.update({
      where: { id: workspaceId },
      data: { weatherLocation: null, weatherLatitude: null, weatherLongitude: null },
    });
  }

  async getForecast(workspaceId: string) {
    const workspace = await this.prisma.workspace.findUniqueOrThrow({
      where: { id: workspaceId },
      select: { weatherLocation: true, weatherLatitude: true, weatherLongitude: true },
    });
    if (!workspace.weatherLocation || workspace.weatherLatitude == null || workspace.weatherLongitude == null) {
      throw new NotFoundException('No location set for this workspace yet');
    }

    const url =
      `https://api.open-meteo.com/v1/forecast?latitude=${workspace.weatherLatitude}&longitude=${workspace.weatherLongitude}` +
      `&current=temperature_2m,relative_humidity_2m,weather_code&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,weather_code` +
      `&forecast_days=4&timezone=auto`;
    const response = await this.fetchUpstream(url);
    if (!response.ok) {
      throw new BadRequestException('Could not fetch the weather forecast right now.');
    }
    const data = (await response.json()) as {
      current: { temperature_2m: number; relative_humidity_2m: number; weather_code: number };
      daily: { time: string[]; temperature_2m_max: number[]; temperature_2m_min: number[]; precipitation_probability_max: number[]; weather_code: number[] };
    };

    return {
      location: workspace.weatherLocation,
      current: {
        temperatureC: Math.round(data.current.temperature_2m),
        humidityPercent: Math.round(data.current.relative_humidity_2m),
        condition: conditionLabel(data.current.weather_code),
      },
      daily: data.daily.time.map((date, i) => ({
        date,
        maxTemperatureC: Math.round(data.daily.temperature_2m_max[i]),
        minTemperatureC: Math.round(data.daily.temperature_2m_min[i]),
        precipitationChancePercent: Math.round(data.daily.precipitation_probability_max[i]),
        condition: conditionLabel(data.daily.weather_code[i]),
      })),
    };
  }
}
