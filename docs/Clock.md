# Clock

Extends [Emitter](Emitter.md)

Emits an event when a part of the date changes, checked every second: `sec`, `min`, `hour`, `day`, `month`, `year`, `wday`, `yday` and `isdst`. Each event gets the `os.date('*t')` table.

## Constructor

`discordia.Clock()`

Inherited from [Emitter](Emitter.md): `on()`, `once()`, `emit()`, `getListeners()`, `removeListener()`, `removeAllListeners()`, `waitFor()`

## Methods

### Clock:start(utc?)

Starts the clock.

- `utc` boolean (optional): Use UTC instead of local time.

### Clock:stop()

Stops the clock.
