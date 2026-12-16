# Date

A point in time with microsecond precision. Without arguments, it is now. Supports adding and subtracting a Time, subtracting a Date, and comparisons.

## Constructor

`discordia.Date(s?, us?)`

- `s` integer: Seconds since 1970.
- `us` integer: Extra microseconds.

## Methods

### Date.fromISO(str)

Creates a date from an ISO 8601 timestamp, like the ones Discord sends.

- `str` string

Returns [Date](Date.md)

### Date.fromSnowflake(id)

Creates a date from the time inside a Discord ID.

- `id` string

Returns [Date](Date.md)

### Date.fromTable(tbl)

Creates a date from an `os.date('*t')` table in local time.

- `tbl` table

Returns [Date](Date.md)

### Date.fromTableUTC(tbl)

Creates a date from an `os.date('!*t')` table in UTC.

- `tbl` table

Returns [Date](Date.md)

### Date.fromSeconds(s)

Creates a date from seconds since 1970.

- `s` integer

Returns [Date](Date.md)

### Date.fromMilliseconds(ms)

Creates a date from milliseconds since 1970.

- `ms` integer

Returns [Date](Date.md)

### Date.fromMicroseconds(us)

Creates a date from microseconds since 1970.

- `us` integer

Returns [Date](Date.md)

### Date:toISO()

Returns the date as an ISO 8601 timestamp in UTC, like `2026-01-01T12:00:00Z`. Discord accepts it for embed timestamps and other dates.

Returns string

### Date:toSnowflake()

Returns the smallest Discord ID of this time, useful for `before` and `after` queries.

Returns string

### Date:toTable()

Returns the date as an `os.date('*t')` table in local time, with `usec`.

Returns table

### Date:toTableUTC()

Returns the date as an `os.date('!*t')` table in UTC, with `usec`.

Returns table

### Date:toString(format?)

Formats the date with `os.date`.

- `format` string (optional)

Returns string

### Date:toSeconds()

Returns the seconds since 1970.

Returns number

### Date:toMilliseconds()

Returns the milliseconds since 1970.

Returns number

### Date:toMicroseconds()

Returns the microseconds since 1970.

Returns number

### Date:toParts()

Returns the whole seconds and the extra microseconds.

Returns integer, integer

### Date:toMention(style?)

Returns a Discord timestamp that shows in each user's time zone, like `<t:1700000000:R>`.

- `style` string (optional): A key of `enums.timestampStyle`, like `relativeTime`.

Returns string
