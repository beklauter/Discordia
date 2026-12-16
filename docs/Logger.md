# Logger

Writes log lines with date and level to the console and, if set, a file. The client has one; `client:log` writes to it.

## Constructor

`discordia.Logger(level)`

- `level` string \| integer: The highest level to write, a name or value of `enums.logLevel`.

## Methods

### Logger:setLevel(level)

Sets the highest level to write.

- `level` string \| integer

### Logger:setDateFormat(format?)

Sets the `os.date` format of the date. Call it without a format for the default.

- `format` string (optional)

### Logger:setStream(stream?)

Sets where console lines are written: anything with a `write` method. Call it without a stream to turn the console output off.

- `stream` table \| userdata (optional)

### Logger:setFile(path?)

Also appends every line to a file. Call it without a path to stop.

- `path` string (optional)

### Logger:enableColors()

Colors the level labels in the console.

### Logger:disableColors()

Writes the level labels without colors.

### Logger:log(level, message, ...?)

Writes a line if `level` is at or below the logger's level. Extra arguments are formatted into `message` with `string.format`.

- `level` string \| integer
- `message` string
- `...` any (optional)
