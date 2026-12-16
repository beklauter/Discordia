# Container

Base class of every Discord object. Objects never change after they are created: each update creates a new object, and the old one keeps its values.

## Properties

| Name | Type | Description |
|---|---|---|
| id | string | The object's ID. |
| createdAt | [Date](Date.md) | When the object was created, read from its snowflake ID. |
| client | [Client](Client.md) | The client that created the object. |

## Methods

### Container:toString()

Returns the object's ID. Used by `tostring(object)`.

Returns string
