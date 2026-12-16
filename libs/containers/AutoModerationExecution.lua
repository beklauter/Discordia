--[=[
@c AutoModerationExecution x Container
@d An action that an auto moderation rule took, received in the `autoModerationActionExecution` event. It has no ID of its own.
]=]

local Container = require('./Container')
local AutoModerationRule = require('./AutoModerationRule')
local class = require('../class')

local AutoModerationExecution, get = class('AutoModerationExecution', Container)

Container._fields(get, {'guild_id', 'action', 'rule_id', 'rule_trigger_type', 'user_id', 'channel_id', 'message_id', 'alert_system_message_id', 'content', 'matched_keyword', 'matched_content'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p action table The raw action that was taken.]=]
--[=[@p ruleId string The ID of the rule.]=]
--[=[@p ruleTriggerType integer A value of `enums.automodTriggerType`.]=]
--[=[@p userId string The ID of the user who triggered the rule.]=]
--[=[@p channelId string? The ID of the channel.]=]
--[=[@p messageId string? The ID of the message. `nil` when the message was blocked.]=]
--[=[@p alertSystemMessageId string? The ID of the alert message.]=]
--[=[@p content string The content that triggered the rule. Empty without the `messageContent` intent.]=]
--[=[@p matchedKeyword string? The keyword that matched.]=]
--[=[@p matchedContent string? The part of the content that matched.]=]

--[=[
@m getRule
@t http
@r AutoModerationRule
@d Requests the rule.
]=]
function AutoModerationExecution:getRule()
	local client = self._client
	return client:_object(AutoModerationRule, self.guildId, client._api:getAutoModerationRule(self.guildId, self.ruleId))
end

return AutoModerationExecution
