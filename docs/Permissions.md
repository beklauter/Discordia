# Permissions

Extends [BitArray](BitArray.md)

A set of Discord permissions. Permissions are given by name, like `'sendMessages'`, or by value of `enums.permission`.

## Constructor

`discordia.Permissions(value?)`

- `value` integer \| string \| table: A permission bit field, like `role.permissions`.

Inherited from [BitArray](BitArray.md): `toString()`, `toBin()`, `toOct()`, `toDec()`, `toHex()`, `toNumber()`, `toTable()`, `copy()`, `toggle()`, `union()`, `intersection()`, `difference()`, `symmetricDifference()`

## Methods

### Permissions.all()

Returns a set with every permission.

Returns [Permissions](Permissions.md)

### Permissions:has(...)

Returns whether every given permission is set.

- `...` string \| integer

Returns boolean

### Permissions:enable(...)

Sets the given permissions.

- `...` string \| integer

### Permissions:disable(...)

Clears the given permissions.

- `...` string \| integer

### Permissions:toArray()

Returns the names of the set permissions, sorted.

Returns string[]
