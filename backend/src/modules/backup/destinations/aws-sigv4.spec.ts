import { describe, expect, it } from 'vitest';
import { encodeRfc3986, signAwsRequest } from './aws-sigv4.js';

describe('AWS Signature V4', () => {
  it('matches the published AWS example (IAM ListUsers, 2015-08-30)', () => {
    const headers = signAwsRequest({
      method: 'GET',
      url: new URL('https://iam.amazonaws.com/?Action=ListUsers&Version=2010-05-08'),
      region: 'us-east-1',
      service: 'iam',
      accessKeyId: 'AKIDEXAMPLE',
      secretAccessKey: 'wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8' },
      now: new Date('2015-08-30T12:36:00Z'),
      includeContentSha256: false,
      doubleEncodePath: true,
    });
    expect(headers.Authorization).toBe(
      'AWS4-HMAC-SHA256 Credential=AKIDEXAMPLE/20150830/us-east-1/iam/aws4_request, SignedHeaders=content-type;host;x-amz-date, Signature=5d672d79c15b13162d9279b0855cfba6789a8edb4c82c400e06b5924a6f2b5d7',
    );
  });

  it('S3 requests sign the payload hash and never put the secret in the headers', () => {
    const headers = signAwsRequest({
      method: 'PUT',
      url: new URL('https://s3.eu-west-1.amazonaws.com/bucket/folder/file.tsmbak'),
      region: 'eu-west-1',
      service: 's3',
      accessKeyId: 'AKIAEXAMPLE1234',
      secretAccessKey: 'top-secret-value',
      body: Buffer.from('hello'),
      now: new Date('2026-12-10T10:00:00Z'),
    });
    expect(headers['x-amz-content-sha256']).toBe('2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824');
    expect(headers['x-amz-date']).toBe('20261210T100000Z');
    expect(headers.Authorization).toContain('SignedHeaders=host;x-amz-content-sha256;x-amz-date');
    expect(JSON.stringify(headers)).not.toContain('top-secret-value');
    expect(headers.host).toBeUndefined();
  });

  it('a different body or time gives a different signature', () => {
    const base = {
      method: 'PUT',
      url: new URL('https://s3.amazonaws.com/b/k'),
      region: 'us-east-1',
      service: 's3',
      accessKeyId: 'AKIAEXAMPLE1234',
      secretAccessKey: 's',
    };
    const a = signAwsRequest({ ...base, body: 'one', now: new Date('2026-01-01T00:00:00Z') }).Authorization;
    const b = signAwsRequest({ ...base, body: 'two', now: new Date('2026-01-01T00:00:00Z') }).Authorization;
    const c = signAwsRequest({ ...base, body: 'one', now: new Date('2026-01-02T00:00:00Z') }).Authorization;
    expect(new Set([a, b, c]).size).toBe(3);
  });

  it('percent-encodes the way AWS requires', () => {
    expect(encodeRfc3986("a b/c!'()*")).toBe('a%20b%2Fc%21%27%28%29%2A');
  });
});
