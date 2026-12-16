--[=[
@c AutoModerationRule x Container
@d An auto moderation rule of a guild.
]=]

local Container = require('./Container')
local class = require('../class')

local AutoModerationRule, get = class('AutoModerationRule', Container)

Container._fields(get, {'guild_id', 'name', 'creator_id', 'event_type', 'trigger_type', 'trigger_metadata', 'actions', 'enabled', 'exempt_roles', 'exempt_channels'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p name string The rule's name.]=]
--[=[@p creatorId string The ID of the user who created it.]=]
--[=[@p eventType integer A value of `enums.automodEventType`.]=]
--[=[@p triggerType integer A value of `enums.automodTriggerType`.]=]
--[=[@p triggerMetadata table The raw trigger settings, like `keyword_filter`.]=]
--[=[@p actions table[] The raw actions.]=]
--[=[@p enabled boolean Whether the rule is on.]=]
--[=[@p exemptRoles string[] The IDs of the roles the rule ignores.]=]
--[=[@p exemptChannels string[] The IDs of the channels the rule ignores.]=]

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r AutoModerationRule
@d Changes the rule. `payload` takes the fields of Discord's Modify Auto Moderation Rule request.
]=]
function AutoModerationRule:edit(payload, reason)
	local client = self._client
	return client:_object(AutoModerationRule, self.guildId, client._api:updateAutoModerationRule(self.guildId, self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the rule.
]=]
function AutoModerationRule:delete(reason)
	return self._client:_done(self._client._api:deleteAutoModerationRule(self.guildId, self.id, reason))
end

return AutoModerationRule
