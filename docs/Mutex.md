# Mutex

Lets one coroutine at a time run a piece of code.

## Constructor

`discordia.Mutex()`

## Methods

### Mutex:lock()

Waits until the mutex is free and takes it.

### Mutex:unlock()

Frees the mutex and wakes the next waiting coroutine. Only the coroutine that holds it can call this.
