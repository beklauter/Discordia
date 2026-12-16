# Time

A duration, stored in microseconds. Supports `+`, `-`, `*`, `/`, `%` and comparisons.

## Constructor

`discordia.Time(value?)`

- `value` number: Microseconds.

## Methods

### Time:toString()

Returns the duration as text, like `1 hour, 5 minutes`.

Returns string

### Time.fromWeeks(t)

Creates a duration from weeks.

- `t` number

Returns [Time](Time.md)

### Time.fromDays(t)

Creates a duration from days.

- `t` number

Returns [Time](Time.md)

### Time.fromHours(t)

Creates a duration from hours.

- `t` number

Returns [Time](Time.md)

### Time.fromMinutes(t)

Creates a duration from minutes.

- `t` number

Returns [Time](Time.md)

### Time.fromSeconds(t)

Creates a duration from seconds.

- `t` number

Returns [Time](Time.md)

### Time.fromMilliseconds(t)

Creates a duration from milliseconds.

- `t` number

Returns [Time](Time.md)

### Time.fromMicroseconds(t)

Creates a duration from microseconds.

- `t` number

Returns [Time](Time.md)

### Time.fromTable(t)

Creates a duration from a table with `weeks`, `days`, `hours`, `minutes`, `seconds`, `milliseconds` and `microseconds`.

- `t` table

Returns [Time](Time.md)

### Time:toWeeks()

Returns the duration in weeks.

Returns number

### Time:toDays()

Returns the duration in days.

Returns number

### Time:toHours()

Returns the duration in hours.

Returns number

### Time:toMinutes()

Returns the duration in minutes.

Returns number

### Time:toSeconds()

Returns the duration in seconds.

Returns number

### Time:toMilliseconds()

Returns the duration in milliseconds.

Returns number

### Time:toMicroseconds()

Returns the duration in microseconds.

Returns number

### Time:toTable()

Returns the duration split into `weeks`, `days`, `hours`, `minutes`, `seconds`, `milliseconds` and `microseconds`.

Returns table
