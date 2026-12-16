# Emitter

Calls listeners when an event is emitted. Each listener runs in its own coroutine, so it may wait for requests.

## Constructor

`discordia.Emitter()`

## Methods

### Emitter:on(eventName, callback)

Adds a listener. Returns the callback, to remove it later.

- `eventName` string
- `callback` function

Returns function

### Emitter:once(eventName, callback)

Adds a listener that is removed after its first call.

- `eventName` string
- `callback` function

Returns function

### Emitter:emit(eventName, ...?)

Calls every listener of the event with the arguments.

- `eventName` string
- `...` any (optional)

### Emitter:getListeners(eventName)

Returns the callbacks of an event.

- `eventName` string

Returns function[]

### Emitter:removeListener(eventName, callback)

Removes a listener. Returns whether it was found.

- `eventName` string
- `callback` function

Returns boolean

### Emitter:removeAllListeners(eventName?)

Removes every listener of an event, or of every event.

- `eventName` string (optional)

### Emitter:waitFor(eventName, timeout?, predicate?)

Waits in the current coroutine until the event is emitted and `predicate` returns true for its arguments. Returns `true` and the arguments, or `false` after `timeout` milliseconds.

- `eventName` string
- `timeout` number (optional)
- `predicate` function (optional)

Returns boolean, any
