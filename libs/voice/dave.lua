local ffi = require('ffi')

local lib
for _, name in ipairs({'dave', 'libdave'}) do
	local loaded, result = pcall(ffi.load, name)
	if loaded then
		lib = result
		break
	end
end
if not lib then
	return nil, 'libdave not found'
end

ffi.cdef [[
typedef struct DAVESessionHandle_s* DAVESessionHandle;
typedef struct DAVECommitResultHandle_s* DAVECommitResultHandle;
typedef struct DAVEWelcomeResultHandle_s* DAVEWelcomeResultHandle;
typedef struct DAVEKeyRatchetHandle_s* DAVEKeyRatchetHandle;
typedef struct DAVEEncryptorHandle_s* DAVEEncryptorHandle;

uint16_t daveMaxSupportedProtocolVersion(void);
void daveFree(void* ptr);

DAVESessionHandle daveSessionCreate(void* context, const char* authSessionId, void* callback, void* userData);
void daveSessionDestroy(DAVESessionHandle session);
void daveSessionInit(DAVESessionHandle session, uint16_t version, uint64_t groupId, const char* selfUserId);
void daveSessionSetExternalSender(DAVESessionHandle session, const uint8_t* externalSender, size_t length);
void daveSessionAddRecognizedUser(DAVESessionHandle session, const char* userId);
void daveSessionRemoveRecognizedUser(DAVESessionHandle session, const char* userId);
void daveSessionProcessProposals(DAVESessionHandle session, const uint8_t* proposals, size_t length, uint8_t** commitWelcomeBytes, size_t* commitWelcomeBytesLength);
DAVECommitResultHandle daveSessionProcessCommit(DAVESessionHandle session, const uint8_t* commit, size_t length);
DAVEWelcomeResultHandle daveSessionProcessWelcome(DAVESessionHandle session, const uint8_t* welcome, size_t length);
void daveSessionGetMarshalledKeyPackage(DAVESessionHandle session, uint8_t** keyPackage, size_t* length);
DAVEKeyRatchetHandle daveSessionGetKeyRatchet(DAVESessionHandle session, const char* userId);
void daveKeyRatchetDestroy(DAVEKeyRatchetHandle keyRatchet);

bool daveCommitResultIsFailed(DAVECommitResultHandle commitResultHandle);
bool daveCommitResultIsIgnored(DAVECommitResultHandle commitResultHandle);
void daveCommitResultDestroy(DAVECommitResultHandle commitResultHandle);
void daveWelcomeResultDestroy(DAVEWelcomeResultHandle welcomeResultHandle);

DAVEEncryptorHandle daveEncryptorCreate(void);
void daveEncryptorDestroy(DAVEEncryptorHandle encryptor);
void daveEncryptorSetKeyRatchet(DAVEEncryptorHandle encryptor, DAVEKeyRatchetHandle keyRatchet);
void daveEncryptorAssignSsrcToCodec(DAVEEncryptorHandle encryptor, uint32_t ssrc, int codecType);
size_t daveEncryptorGetMaxCiphertextByteSize(DAVEEncryptorHandle encryptor, int mediaType, size_t frameSize);
int daveEncryptorEncrypt(DAVEEncryptorHandle encryptor, int mediaType, uint32_t ssrc, const uint8_t* frame, size_t frameLength, uint8_t* encryptedFrame, size_t encryptedFrameCapacity, size_t* bytesWritten);
]]

local CODEC_OPUS = 1
local MEDIA_AUDIO = 0

local dave = {}

local function uint64(id)
	local n = ffi.new('uint64_t', 0)
	for digit in id:gmatch('%d') do
		n = n * 10 + tonumber(digit)
	end
	return n
end

local Session = {}
Session.__index = Session

function dave.maxProtocolVersion()
	return lib.daveMaxSupportedProtocolVersion()
end

function dave.Session(userId)
	local handle = ffi.gc(lib.daveSessionCreate(nil, nil, nil, nil), lib.daveSessionDestroy)
	return setmetatable({handle = handle, userId = userId}, Session)
end

function Session:init(version, groupId)
	return lib.daveSessionInit(self.handle, version, uint64(groupId), self.userId)
end

function Session:setExternalSender(bytes)
	return lib.daveSessionSetExternalSender(self.handle, bytes, #bytes)
end

function Session:addUser(userId)
	return lib.daveSessionAddRecognizedUser(self.handle, userId)
end

function Session:removeUser(userId)
	return lib.daveSessionRemoveRecognizedUser(self.handle, userId)
end

local function output(call)
	local data, length = ffi.new('uint8_t*[1]'), ffi.new('size_t[1]')
	call(data, length)
	if data[0] == nil then return end
	local str = ffi.string(data[0], length[0])
	lib.daveFree(data[0])
	if #str > 0 then return str end
end

function Session:keyPackage()
	return output(function(data, length)
		return lib.daveSessionGetMarshalledKeyPackage(self.handle, data, length)
	end)
end

function Session:processProposals(bytes)
	return output(function(data, length)
		return lib.daveSessionProcessProposals(self.handle, bytes, #bytes, data, length)
	end)
end

function Session:processCommit(bytes)
	local result = lib.daveSessionProcessCommit(self.handle, bytes, #bytes)
	if result == nil then return false end
	local failed, ignored = lib.daveCommitResultIsFailed(result), lib.daveCommitResultIsIgnored(result)
	lib.daveCommitResultDestroy(result)
	return not failed, ignored
end

function Session:processWelcome(bytes)
	local result = lib.daveSessionProcessWelcome(self.handle, bytes, #bytes)
	if result == nil then return false end
	lib.daveWelcomeResultDestroy(result)
	return true
end

function Session:keyRatchet()
	local handle = lib.daveSessionGetKeyRatchet(self.handle, self.userId)
	if handle == nil then return end
	return ffi.gc(handle, lib.daveKeyRatchetDestroy)
end

local Encryptor = {}
Encryptor.__index = Encryptor

function dave.Encryptor(ssrc)
	local handle = ffi.gc(lib.daveEncryptorCreate(), lib.daveEncryptorDestroy)
	lib.daveEncryptorAssignSsrcToCodec(handle, ssrc, CODEC_OPUS)
	return setmetatable({handle = handle, ssrc = ssrc}, Encryptor)
end

function Encryptor:setKeyRatchet(ratchet)
	return lib.daveEncryptorSetKeyRatchet(self.handle, ratchet)
end

function Encryptor:encrypt(frame, length)
	local capacity = lib.daveEncryptorGetMaxCiphertextByteSize(self.handle, MEDIA_AUDIO, length)
	local out = ffi.new('uint8_t[?]', capacity)
	local written = ffi.new('size_t[1]')
	local code = lib.daveEncryptorEncrypt(self.handle, MEDIA_AUDIO, self.ssrc, frame, length, out, capacity, written)
	if code ~= 0 then
		return nil, code
	end
	return out, tonumber(written[0])
end

return dave
