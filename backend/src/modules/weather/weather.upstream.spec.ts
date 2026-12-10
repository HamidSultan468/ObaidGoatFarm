import { BadRequestException, ServiceUnavailableException } from '@nestjs/common';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { WeatherService } from './weather.service.js';

const prisma = {
  workspace: {
    update: vi.fn().mockResolvedValue({}),
    findUniqueOrThrow: vi.fn().mockResolvedValue({ weatherLocation: 'Lahore, Pakistan', weatherLatitude: 31.55, weatherLongitude: 74.34 }),
  },
};
const service = () => new WeatherService(prisma as never);
const json = (body: unknown, ok = true) => ({ ok, json: () => Promise.resolve(body) }) as Response;

afterEach(() => vi.unstubAllGlobals());

describe('weather upstream failures', () => {
  it('a timeout or network error while looking up the location is a 503, never a bare 500', async () => {
    vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new TypeError('fetch failed')));
    await expect(service().setLocation('w1', 'Lahore')).rejects.toBeInstanceOf(ServiceUnavailableException);
    expect(prisma.workspace.update).not.toHaveBeenCalled();
  });

  it('a network error while loading the forecast is a 503', async () => {
    vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new DOMException('timed out', 'TimeoutError')));
    await expect(service().getForecast('w1')).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('an unknown city is still a clear 400 and saves nothing', async () => {
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(json({})));
    await expect(service().setLocation('w1', 'Nowhereville')).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.workspace.update).not.toHaveBeenCalled();
  });

  it('a found city is stored with its coordinates and the live forecast is returned', async () => {
    const forecast = {
      current: { temperature_2m: 30.6, relative_humidity_2m: 41, weather_code: 0 },
      daily: { time: ['2026-12-10'], temperature_2m_max: [31], temperature_2m_min: [14], precipitation_probability_max: [5], weather_code: [0] },
    };
    vi.stubGlobal('fetch', vi.fn().mockResolvedValueOnce(json({ results: [{ name: 'Lahore', country: 'Pakistan', latitude: 31.55, longitude: 74.34 }] })).mockResolvedValueOnce(json(forecast)));
    const result = await service().setLocation('w1', 'Lahore');
    expect(prisma.workspace.update).toHaveBeenCalledWith({ where: { id: 'w1' }, data: { weatherLocation: 'Lahore, Pakistan', weatherLatitude: 31.55, weatherLongitude: 74.34 } });
    expect(result.current).toEqual({ temperatureC: 31, humidityPercent: 41, condition: 'Clear' });
  });
});
