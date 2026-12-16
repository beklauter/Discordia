# Iterable&lt;T&gt;

A read-only list of objects. `pairs` gives each object by its ID, `ipairs` and `#` work like on an array.

## Methods

### Iterable:get(key)

Returns the object with this ID, or at this index for a number.

- `key` string \| integer

Returns T?

### Iterable:sort(sorter)

Sorts the list in place, like `table.sort`.

- `sorter` function

### Iterable:iter()

Returns an iterator over the objects, for `for obj in iterable:iter() do`.

Returns function

### Iterable:filter(fn)

Returns a new Iterable with the objects for which `fn` returns true.

- `fn` function

Returns [Iterable](Iterable.md)&lt;T&gt;

### Iterable:count(fn)

Returns how many objects `fn` returns true for.

- `fn` function

Returns integer

### Iterable:find(fn)

Returns the first object for which `fn` returns true.

- `fn` function

Returns T?

### Iterable:forEach(fn)

Calls `fn` with every object.

- `fn` function

### Iterable:toArray()

Returns the objects as a new array.

Returns T[]

### Iterable:toTable()

Returns the objects as a new table by ID.

Returns table

### Iterable:random()

Returns a random object.

Returns T?

### Iterable:copy()

Returns a copy of the list.

Returns [Iterable](Iterable.md)&lt;T&gt;

### Iterable:select(...)

Returns a row for every object with the values of these properties, like `members:select('id', 'name')`.

- `...` string

Returns table[]
