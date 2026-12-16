local Container = require('./Container')
local AutoModerationRule = require('./AutoModerationRule')
local class = require('../class')

local AutoModerationExecution, get = class('AutoModerationExecution', Container)

Container.fields(get, {'guild_id', 'action', 'rule_id', 'rule_trigger_type', 'user_id', 'channel_id', 'message_id', 'alert_system_message_id', 'content', 'matched_keyword', 'matched_content'})

function AutoModerationExecution:getRule()
	local client = self._client
	return client:_object(AutoModerationRule, self.guildId, client._api:getAutoModerationRule(self.guildId, self.ruleId))
end

return AutoModerationExecution
