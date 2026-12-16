# BitArray

A bit field of any size. Bits are counted from 1.

## Constructor

`discordia.BitArray(value?, base?)`

- `value` integer \| string \| table: A number, a number as a string, a list of bit positions, or another BitArray.
- `base` integer: The base of a string value, 2 to 36.

## Methods

### BitArray:toString(base?, length?)

Returns the bits as a number in a base, default 2.

- `base` integer (optional)
- `length` integer (optional): Pad with zeros to this length.

Returns string

### BitArray:toBin(length?)

Returns the bits in base 2.

- `length` integer (optional)

Returns string

### BitArray:toOct(length?)

Returns the bits in base 8.

- `length` integer (optional)

Returns string

### BitArray:toDec(length?)

Returns the bits in base 10, the format Discord uses for permissions.

- `length` integer (optional)

Returns string

### BitArray:toHex(length?)

Returns the bits in base 16.

- `length` integer (optional)

Returns string

### BitArray:toNumber()

Returns the bits as a Lua number. Large values lose precision.

Returns number

### BitArray:toTable(filter)

Returns a table with the same keys as `filter`, where each value is whether that bit is set.

- `filter` table

Returns table

### BitArray:copy()

Returns a copy.

Returns [BitArray](BitArray.md)

### BitArray:has(n)

Returns whether a bit is set.

- `n` integer

Returns boolean

### BitArray:enable(n)

Sets a bit.

- `n` integer

### BitArray:disable(n)

Clears a bit.

- `n` integer

### BitArray:toggle(n)

Flips a bit.

- `n` integer

### BitArray:union(other)

Returns the bits set in either.

- `other` [BitArray](BitArray.md) \| integer \| string

Returns [BitArray](BitArray.md)

### BitArray:intersection(other)

Returns the bits set in both.

- `other` [BitArray](BitArray.md) \| integer \| string

Returns [BitArray](BitArray.md)

### BitArray:difference(other)

Returns the bits set here but not in `other`.

- `other` [BitArray](BitArray.md) \| integer \| string

Returns [BitArray](BitArray.md)

### BitArray:symmetricDifference(other)

Returns the bits set in exactly one of them.

- `other` [BitArray](BitArray.md) \| integer \| string

Returns [BitArray](BitArray.md)
