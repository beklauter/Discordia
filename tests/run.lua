require('./test-class')

require('./test-bitarray')
require('./test-color')
require('./test-emitter')
require('./test-iterable')
require('./test-mutex')
require('./test-logger')
require('./test-time')
require('./test-api')
require('./test-gateway')
require('./test-events')
require('./test-more-events')
require('./test-methods')
require('./test-interactions')
require('./test-basics')
require('./test-examples')
require('./test-voice')
require('./test-docs')

require('./test-clock') -- Clock depends on Emitter
require('./test-date') -- Date depends on Time
require('./test-stopwatch') -- Stopwatch depends on Time