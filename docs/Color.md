# Color

An RGB color, like a role or embed color. Supports `+`, `-`, `*`, `/` and comparisons.

## Constructor

`discordia.Color(value?, base?)`

- `value` integer \| string: The color as a number.
- `base` integer: The base of a string value.

## Properties

| Name | Type | Description |
|---|---|---|
| r | integer | The red part, 0 to 255. |
| g | integer | The green part, 0 to 255. |
| b | integer | The blue part, 0 to 255. |

## Methods

### Color.fromDec(dec)

Creates a color from a decimal number.

- `dec` integer \| string

Returns [Color](Color.md)

### Color.fromHex(hex)

Creates a color from a hex string, like `FF8800`.

- `hex` string

Returns [Color](Color.md)

### Color.fromRGB(r, g, b)

Creates a color from red, green and blue, each 0 to 255.

- `r` integer
- `g` integer
- `b` integer

Returns [Color](Color.md)

### Color.fromHSV(h, s, v)

Creates a color from hue (0 to 360), saturation and value (0 to 1).

- `h` number
- `s` number
- `v` number

Returns [Color](Color.md)

### Color.fromHSL(h, s, l)

Creates a color from hue (0 to 360), saturation and lightness (0 to 1).

- `h` number
- `s` number
- `l` number

Returns [Color](Color.md)

### Color:lerp(other, t)

Returns the color between this one and `other`: 0 is this color, 1 is `other`.

- `other` [Color](Color.md)
- `t` number

Returns [Color](Color.md)

### Color:toString()

Returns the color as text, like `#FF8800 (255, 136, 0)`.

Returns string

### Color:toDec()

Returns the color as a number, as Discord uses it.

Returns integer

### Color:toHex()

Returns the color as a hex string, like `FF8800`.

Returns string

### Color:toRGB()

Returns red, green and blue.

Returns integer, integer, integer

### Color:toHSV()

Returns hue, saturation and value.

Returns number, number, number

### Color:toHSL()

Returns hue, saturation and lightness.

Returns number, number, number

### Color:copy()

Returns a copy of the color.

Returns [Color](Color.md)
