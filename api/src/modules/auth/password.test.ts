import { expect, it } from 'vitest';

import { passwordPattern } from './password';

it.each([
  ['Abcdef1!', true],
  [`Ab1!${'x'.repeat(124)}`, true],
  ['Abcde1!', false],
  [`Ab1!${'x'.repeat(125)}`, false],
  ['ABCDEF1!', false],
  ['abcdef1!', false],
  ['Abcdefg!', false],
  ['Abcdefg1', false],
  ['Abcdef 1', false],
  ['Abcdef1é', false],
  ['Abcdef1~', false],
  ['Abcdef1!é ', true],
])('%s is strong: %s', (password, isStrong) => {
  expect(passwordPattern.test(password)).toBe(isStrong);
});

it.each('! @ # $ % & * - _ .'.split(' '))(
  'takes %s as the symbol',
  (symbol) => {
    expect(passwordPattern.test(`Abcdef1${symbol}`)).toBe(true);
  },
);
