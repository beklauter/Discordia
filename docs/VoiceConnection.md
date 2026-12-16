# VoiceConnection

A connection to a voice channel, from `channel:join()`. It plays audio, encrypted end-to-end with DAVE, and reconnects on its own after network drops.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| channelId | string? | The ID of the voice channel. |
| ready | boolean | Whether audio can be played. |
| playing | boolean | Whether audio is playing. |
| paused | boolean | Whether playing is paused. |

## Methods

### VoiceConnection:log(level, message, ...?)

Writes a log line through the client, prefixed with the guild ID.

- `level` string \| integer
- `message` string
- `...` any (optional)

### VoiceConnection:playPCM(source, duration?)

Plays 48 kHz stereo 16-bit PCM and waits until it ends: a string, a function that returns two samples per call, or a stream with a `read(bytes)` method. Returns the milliseconds played and why it stopped.

- `source` string \| function \| table
- `duration` number (optional): Stop after these milliseconds.

Returns number?, string

### VoiceConnection:playFFmpeg(path, duration?)

Plays a file or URL through ffmpeg and waits until it ends. Returns the milliseconds played and why it stopped.

- `path` string
- `duration` number (optional): Stop after these milliseconds.

Returns number?, string

### VoiceConnection:pause()

Pauses playing.

### VoiceConnection:resume()

Continues playing.

### VoiceConnection:stop()

Stops playing. The waiting `play` call returns.

### VoiceConnection:setBitrate(bitrate)

Sets the Opus bitrate in bits per second, default 64000.

- `bitrate` integer

### VoiceConnection:setComplexity(complexity)

Sets the Opus encoder complexity, 0 to 10, default 5.

- `complexity` integer

### VoiceConnection:close(reason?)

Leaves the voice channel.

- `reason` string (optional): Shown in the `voiceDisconnect` event.
