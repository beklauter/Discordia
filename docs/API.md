# API

`client.api` has a method for every endpoint of the Discord REST API, generated from Discord's OpenAPI specification. Each method returns the decoded response, or `nil` and an error message.

| Method | Request |
|---|---|
| `getMyApplication()` | `GET /applications/@me` |
| `updateMyApplication(body, reason)` | `PATCH /applications/@me` |
| `getApplication(application_id)` | `GET /applications/{application_id}` |
| `updateApplication(application_id, body, reason)` | `PATCH /applications/{application_id}` |
| `applicationsGetActivityInstance(application_id, instance_id)` | `GET /applications/{application_id}/activity-instances/{instance_id}` |
| `uploadApplicationAttachment(application_id, body, reason)` | `POST /applications/{application_id}/attachment` |
| `listApplicationCommands(application_id, query)` | `GET /applications/{application_id}/commands` |
| `createApplicationCommand(application_id, body, reason)` | `POST /applications/{application_id}/commands` |
| `bulkSetApplicationCommands(application_id, body, reason)` | `PUT /applications/{application_id}/commands` |
| `getApplicationCommand(application_id, command_id)` | `GET /applications/{application_id}/commands/{command_id}` |
| `updateApplicationCommand(application_id, command_id, body, reason)` | `PATCH /applications/{application_id}/commands/{command_id}` |
| `deleteApplicationCommand(application_id, command_id, reason)` | `DELETE /applications/{application_id}/commands/{command_id}` |
| `listApplicationEmojis(application_id)` | `GET /applications/{application_id}/emojis` |
| `createApplicationEmoji(application_id, body, reason)` | `POST /applications/{application_id}/emojis` |
| `getApplicationEmoji(application_id, emoji_id)` | `GET /applications/{application_id}/emojis/{emoji_id}` |
| `updateApplicationEmoji(application_id, emoji_id, body, reason)` | `PATCH /applications/{application_id}/emojis/{emoji_id}` |
| `deleteApplicationEmoji(application_id, emoji_id, reason)` | `DELETE /applications/{application_id}/emojis/{emoji_id}` |
| `getEntitlements(application_id, query)` | `GET /applications/{application_id}/entitlements` |
| `createEntitlement(application_id, body, reason)` | `POST /applications/{application_id}/entitlements` |
| `getEntitlement(application_id, entitlement_id)` | `GET /applications/{application_id}/entitlements/{entitlement_id}` |
| `deleteEntitlement(application_id, entitlement_id, reason)` | `DELETE /applications/{application_id}/entitlements/{entitlement_id}` |
| `consumeEntitlement(application_id, entitlement_id, reason)` | `POST /applications/{application_id}/entitlements/{entitlement_id}/consume` |
| `listGuildApplicationCommands(application_id, guild_id, query)` | `GET /applications/{application_id}/guilds/{guild_id}/commands` |
| `createGuildApplicationCommand(application_id, guild_id, body, reason)` | `POST /applications/{application_id}/guilds/{guild_id}/commands` |
| `bulkSetGuildApplicationCommands(application_id, guild_id, body, reason)` | `PUT /applications/{application_id}/guilds/{guild_id}/commands` |
| `listGuildApplicationCommandPermissions(application_id, guild_id)` | `GET /applications/{application_id}/guilds/{guild_id}/commands/permissions` |
| `getGuildApplicationCommand(application_id, guild_id, command_id)` | `GET /applications/{application_id}/guilds/{guild_id}/commands/{command_id}` |
| `updateGuildApplicationCommand(application_id, guild_id, command_id, body, reason)` | `PATCH /applications/{application_id}/guilds/{guild_id}/commands/{command_id}` |
| `deleteGuildApplicationCommand(application_id, guild_id, command_id, reason)` | `DELETE /applications/{application_id}/guilds/{guild_id}/commands/{command_id}` |
| `getGuildApplicationCommandPermissions(application_id, guild_id, command_id)` | `GET /applications/{application_id}/guilds/{guild_id}/commands/{command_id}/permissions` |
| `setGuildApplicationCommandPermissions(application_id, guild_id, command_id, body, reason)` | `PUT /applications/{application_id}/guilds/{guild_id}/commands/{command_id}/permissions` |
| `getApplicationRoleConnectionsMetadata(application_id)` | `GET /applications/{application_id}/role-connections/metadata` |
| `updateApplicationRoleConnectionsMetadata(application_id, body, reason)` | `PUT /applications/{application_id}/role-connections/metadata` |
| `getChannel(channel_id)` | `GET /channels/{channel_id}` |
| `updateChannel(channel_id, body, reason)` | `PATCH /channels/{channel_id}` |
| `deleteChannel(channel_id, reason)` | `DELETE /channels/{channel_id}` |
| `followChannel(channel_id, body, reason)` | `POST /channels/{channel_id}/followers` |
| `listChannelInvites(channel_id)` | `GET /channels/{channel_id}/invites` |
| `createChannelInvite(channel_id, body, files, reason)` | `POST /channels/{channel_id}/invites` |
| `listMessages(channel_id, query)` | `GET /channels/{channel_id}/messages` |
| `createMessage(channel_id, body, files, reason)` | `POST /channels/{channel_id}/messages` |
| `bulkDeleteMessages(channel_id, body, reason)` | `POST /channels/{channel_id}/messages/bulk-delete` |
| `listPins(channel_id, query)` | `GET /channels/{channel_id}/messages/pins` |
| `createPin(channel_id, message_id, reason)` | `PUT /channels/{channel_id}/messages/pins/{message_id}` |
| `deletePin(channel_id, message_id, reason)` | `DELETE /channels/{channel_id}/messages/pins/{message_id}` |
| `getMessage(channel_id, message_id)` | `GET /channels/{channel_id}/messages/{message_id}` |
| `updateMessage(channel_id, message_id, body, files, reason)` | `PATCH /channels/{channel_id}/messages/{message_id}` |
| `deleteMessage(channel_id, message_id, reason)` | `DELETE /channels/{channel_id}/messages/{message_id}` |
| `crosspostMessage(channel_id, message_id, reason)` | `POST /channels/{channel_id}/messages/{message_id}/crosspost` |
| `deleteAllMessageReactions(channel_id, message_id, reason)` | `DELETE /channels/{channel_id}/messages/{message_id}/reactions` |
| `listMessageReactionsByEmoji(channel_id, message_id, emoji_name, query)` | `GET /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}` |
| `deleteAllMessageReactionsByEmoji(channel_id, message_id, emoji_name, reason)` | `DELETE /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}` |
| `addMyMessageReaction(channel_id, message_id, emoji_name, reason)` | `PUT /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/@me` |
| `deleteMyMessageReaction(channel_id, message_id, emoji_name, reason)` | `DELETE /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/@me` |
| `deleteUserMessageReaction(channel_id, message_id, emoji_name, user_id, reason)` | `DELETE /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/{user_id}` |
| `createThreadFromMessage(channel_id, message_id, body, reason)` | `POST /channels/{channel_id}/messages/{message_id}/threads` |
| `getChannelMemberPermissions(channel_id, user_id, query)` | `GET /channels/{channel_id}/permissions/member/{user_id}` |
| `getChannelRolePermissions(channel_id, role_id, query)` | `GET /channels/{channel_id}/permissions/role/{role_id}` |
| `setChannelPermissionOverwrite(channel_id, overwrite_id, body, reason)` | `PUT /channels/{channel_id}/permissions/{overwrite_id}` |
| `deleteChannelPermissionOverwrite(channel_id, overwrite_id, reason)` | `DELETE /channels/{channel_id}/permissions/{overwrite_id}` |
| `deprecatedListPins(channel_id)` | `GET /channels/{channel_id}/pins` |
| `deprecatedCreatePin(channel_id, message_id, reason)` | `PUT /channels/{channel_id}/pins/{message_id}` |
| `deprecatedDeletePin(channel_id, message_id, reason)` | `DELETE /channels/{channel_id}/pins/{message_id}` |
| `getAnswerVoters(channel_id, message_id, answer_id, query)` | `GET /channels/{channel_id}/polls/{message_id}/answers/{answer_id}` |
| `pollExpire(channel_id, message_id, reason)` | `POST /channels/{channel_id}/polls/{message_id}/expire` |
| `addGroupDmUser(channel_id, user_id, body, reason)` | `PUT /channels/{channel_id}/recipients/{user_id}` |
| `deleteGroupDmUser(channel_id, user_id, reason)` | `DELETE /channels/{channel_id}/recipients/{user_id}` |
| `sendSoundboardSound(channel_id, body, reason)` | `POST /channels/{channel_id}/send-soundboard-sound` |
| `listThreadMembers(channel_id, query)` | `GET /channels/{channel_id}/thread-members` |
| `joinThread(channel_id, reason)` | `PUT /channels/{channel_id}/thread-members/@me` |
| `leaveThread(channel_id, reason)` | `DELETE /channels/{channel_id}/thread-members/@me` |
| `getThreadMember(channel_id, user_id, query)` | `GET /channels/{channel_id}/thread-members/{user_id}` |
| `addThreadMember(channel_id, user_id, reason)` | `PUT /channels/{channel_id}/thread-members/{user_id}` |
| `deleteThreadMember(channel_id, user_id, reason)` | `DELETE /channels/{channel_id}/thread-members/{user_id}` |
| `createThread(channel_id, body, files, reason)` | `POST /channels/{channel_id}/threads` |
| `listPrivateArchivedThreads(channel_id, query)` | `GET /channels/{channel_id}/threads/archived/private` |
| `listPublicArchivedThreads(channel_id, query)` | `GET /channels/{channel_id}/threads/archived/public` |
| `threadSearch(channel_id, query)` | `GET /channels/{channel_id}/threads/search` |
| `triggerTypingIndicator(channel_id, reason)` | `POST /channels/{channel_id}/typing` |
| `listMyPrivateArchivedThreads(channel_id, query)` | `GET /channels/{channel_id}/users/@me/threads/archived/private` |
| `updateVoiceChannelStatus(channel_id, body, reason)` | `PUT /channels/{channel_id}/voice-status` |
| `listChannelWebhooks(channel_id)` | `GET /channels/{channel_id}/webhooks` |
| `createWebhook(channel_id, body, reason)` | `POST /channels/{channel_id}/webhooks` |
| `getGateway()` | `GET /gateway` |
| `getBotGateway()` | `GET /gateway/bot` |
| `getGuildTemplate(code)` | `GET /guilds/templates/{code}` |
| `getGuild(guild_id, query)` | `GET /guilds/{guild_id}` |
| `updateGuild(guild_id, body, reason)` | `PATCH /guilds/{guild_id}` |
| `listGuildAuditLogEntries(guild_id, query)` | `GET /guilds/{guild_id}/audit-logs` |
| `listAutoModerationRules(guild_id)` | `GET /guilds/{guild_id}/auto-moderation/rules` |
| `createAutoModerationRule(guild_id, body, reason)` | `POST /guilds/{guild_id}/auto-moderation/rules` |
| `getAutoModerationRule(guild_id, rule_id)` | `GET /guilds/{guild_id}/auto-moderation/rules/{rule_id}` |
| `updateAutoModerationRule(guild_id, rule_id, body, reason)` | `PATCH /guilds/{guild_id}/auto-moderation/rules/{rule_id}` |
| `deleteAutoModerationRule(guild_id, rule_id, reason)` | `DELETE /guilds/{guild_id}/auto-moderation/rules/{rule_id}` |
| `listGuildBans(guild_id, query)` | `GET /guilds/{guild_id}/bans` |
| `getGuildBan(guild_id, user_id)` | `GET /guilds/{guild_id}/bans/{user_id}` |
| `banUserFromGuild(guild_id, user_id, body, reason)` | `PUT /guilds/{guild_id}/bans/{user_id}` |
| `unbanUserFromGuild(guild_id, user_id, reason)` | `DELETE /guilds/{guild_id}/bans/{user_id}` |
| `bulkBanUsersFromGuild(guild_id, body, reason)` | `POST /guilds/{guild_id}/bulk-ban` |
| `listGuildChannels(guild_id)` | `GET /guilds/{guild_id}/channels` |
| `createGuildChannel(guild_id, body, reason)` | `POST /guilds/{guild_id}/channels` |
| `bulkUpdateGuildChannels(guild_id, body, reason)` | `PATCH /guilds/{guild_id}/channels` |
| `listGuildEmojis(guild_id)` | `GET /guilds/{guild_id}/emojis` |
| `createGuildEmoji(guild_id, body, reason)` | `POST /guilds/{guild_id}/emojis` |
| `getGuildEmoji(guild_id, emoji_id)` | `GET /guilds/{guild_id}/emojis/{emoji_id}` |
| `updateGuildEmoji(guild_id, emoji_id, body, reason)` | `PATCH /guilds/{guild_id}/emojis/{emoji_id}` |
| `deleteGuildEmoji(guild_id, emoji_id, reason)` | `DELETE /guilds/{guild_id}/emojis/{emoji_id}` |
| `updateGuildIncidentActions(guild_id, body, reason)` | `PUT /guilds/{guild_id}/incident-actions` |
| `listGuildIntegrations(guild_id)` | `GET /guilds/{guild_id}/integrations` |
| `deleteGuildIntegration(guild_id, integration_id, reason)` | `DELETE /guilds/{guild_id}/integrations/{integration_id}` |
| `listGuildInvites(guild_id)` | `GET /guilds/{guild_id}/invites` |
| `listGuildMembers(guild_id, query)` | `GET /guilds/{guild_id}/members` |
| `updateMyGuildMember(guild_id, body, reason)` | `PATCH /guilds/{guild_id}/members/@me` |
| `searchGuildMembers(guild_id, query)` | `GET /guilds/{guild_id}/members/search` |
| `getGuildMember(guild_id, user_id)` | `GET /guilds/{guild_id}/members/{user_id}` |
| `addGuildMember(guild_id, user_id, body, reason)` | `PUT /guilds/{guild_id}/members/{user_id}` |
| `updateGuildMember(guild_id, user_id, body, reason)` | `PATCH /guilds/{guild_id}/members/{user_id}` |
| `deleteGuildMember(guild_id, user_id, reason)` | `DELETE /guilds/{guild_id}/members/{user_id}` |
| `addGuildMemberRole(guild_id, user_id, role_id, reason)` | `PUT /guilds/{guild_id}/members/{user_id}/roles/{role_id}` |
| `deleteGuildMemberRole(guild_id, user_id, role_id, reason)` | `DELETE /guilds/{guild_id}/members/{user_id}/roles/{role_id}` |
| `guildSearch(guild_id, query)` | `GET /guilds/{guild_id}/messages/search` |
| `getGuildNewMemberWelcome(guild_id)` | `GET /guilds/{guild_id}/new-member-welcome` |
| `getGuildsOnboarding(guild_id)` | `GET /guilds/{guild_id}/onboarding` |
| `putGuildsOnboarding(guild_id, body, reason)` | `PUT /guilds/{guild_id}/onboarding` |
| `getGuildMemberPermissions(guild_id, user_id)` | `GET /guilds/{guild_id}/permissions/member/{user_id}` |
| `getGuildRolePermissions(guild_id, role_id)` | `GET /guilds/{guild_id}/permissions/role/{role_id}` |
| `getGuildPreview(guild_id)` | `GET /guilds/{guild_id}/preview` |
| `previewPruneGuild(guild_id, query)` | `GET /guilds/{guild_id}/prune` |
| `pruneGuild(guild_id, body, reason)` | `POST /guilds/{guild_id}/prune` |
| `listGuildVoiceRegions(guild_id)` | `GET /guilds/{guild_id}/regions` |
| `getGuildJoinRequests(guild_id, query)` | `GET /guilds/{guild_id}/requests` |
| `actionGuildJoinRequest(guild_id, request_id, body, reason)` | `PATCH /guilds/{guild_id}/requests/{request_id}` |
| `listGuildRoles(guild_id)` | `GET /guilds/{guild_id}/roles` |
| `createGuildRole(guild_id, body, reason)` | `POST /guilds/{guild_id}/roles` |
| `bulkUpdateGuildRoles(guild_id, body, reason)` | `PATCH /guilds/{guild_id}/roles` |
| `guildRoleMemberCounts(guild_id)` | `GET /guilds/{guild_id}/roles/member-counts` |
| `getGuildRole(guild_id, role_id)` | `GET /guilds/{guild_id}/roles/{role_id}` |
| `updateGuildRole(guild_id, role_id, body, reason)` | `PATCH /guilds/{guild_id}/roles/{role_id}` |
| `deleteGuildRole(guild_id, role_id, reason)` | `DELETE /guilds/{guild_id}/roles/{role_id}` |
| `listGuildScheduledEvents(guild_id, query)` | `GET /guilds/{guild_id}/scheduled-events` |
| `createGuildScheduledEvent(guild_id, body, reason)` | `POST /guilds/{guild_id}/scheduled-events` |
| `getGuildScheduledEvent(guild_id, guild_scheduled_event_id, query)` | `GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}` |
| `updateGuildScheduledEvent(guild_id, guild_scheduled_event_id, body, reason)` | `PATCH /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}` |
| `deleteGuildScheduledEvent(guild_id, guild_scheduled_event_id, reason)` | `DELETE /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}` |
| `createGuildScheduledEventException(guild_id, guild_scheduled_event_id, body, reason)` | `POST /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions` |
| `updateGuildScheduledEventException(guild_id, guild_scheduled_event_id, exception_id, body, reason)` | `PATCH /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions/{exception_id}` |
| `deleteGuildScheduledEventException(guild_id, guild_scheduled_event_id, exception_id, reason)` | `DELETE /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions/{exception_id}` |
| `listGuildScheduledEventUsers(guild_id, guild_scheduled_event_id, query)` | `GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/users` |
| `countGuildScheduledEventUsers(guild_id, guild_scheduled_event_id, query)` | `GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/users/counts` |
| `listGuildScheduledEventExceptionUsers(guild_id, guild_scheduled_event_id, guild_scheduled_event_exception_id, query)` | `GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/{guild_scheduled_event_exception_id}/users` |
| `listGuildSoundboardSounds(guild_id)` | `GET /guilds/{guild_id}/soundboard-sounds` |
| `createGuildSoundboardSound(guild_id, body, reason)` | `POST /guilds/{guild_id}/soundboard-sounds` |
| `getGuildSoundboardSound(guild_id, sound_id)` | `GET /guilds/{guild_id}/soundboard-sounds/{sound_id}` |
| `updateGuildSoundboardSound(guild_id, sound_id, body, reason)` | `PATCH /guilds/{guild_id}/soundboard-sounds/{sound_id}` |
| `deleteGuildSoundboardSound(guild_id, sound_id, reason)` | `DELETE /guilds/{guild_id}/soundboard-sounds/{sound_id}` |
| `listGuildStickers(guild_id)` | `GET /guilds/{guild_id}/stickers` |
| `createGuildSticker(guild_id, body, reason)` | `POST /guilds/{guild_id}/stickers` |
| `getGuildSticker(guild_id, sticker_id)` | `GET /guilds/{guild_id}/stickers/{sticker_id}` |
| `updateGuildSticker(guild_id, sticker_id, body, reason)` | `PATCH /guilds/{guild_id}/stickers/{sticker_id}` |
| `deleteGuildSticker(guild_id, sticker_id, reason)` | `DELETE /guilds/{guild_id}/stickers/{sticker_id}` |
| `listGuildTemplates(guild_id)` | `GET /guilds/{guild_id}/templates` |
| `createGuildTemplate(guild_id, body, reason)` | `POST /guilds/{guild_id}/templates` |
| `syncGuildTemplate(guild_id, code, reason)` | `PUT /guilds/{guild_id}/templates/{code}` |
| `updateGuildTemplate(guild_id, code, body, reason)` | `PATCH /guilds/{guild_id}/templates/{code}` |
| `deleteGuildTemplate(guild_id, code, reason)` | `DELETE /guilds/{guild_id}/templates/{code}` |
| `getActiveGuildThreads(guild_id)` | `GET /guilds/{guild_id}/threads/active` |
| `getGuildVanityUrl(guild_id)` | `GET /guilds/{guild_id}/vanity-url` |
| `getSelfVoiceState(guild_id)` | `GET /guilds/{guild_id}/voice-states/@me` |
| `updateSelfVoiceState(guild_id, body, reason)` | `PATCH /guilds/{guild_id}/voice-states/@me` |
| `getVoiceState(guild_id, user_id)` | `GET /guilds/{guild_id}/voice-states/{user_id}` |
| `updateVoiceState(guild_id, user_id, body, reason)` | `PATCH /guilds/{guild_id}/voice-states/{user_id}` |
| `getGuildWebhooks(guild_id)` | `GET /guilds/{guild_id}/webhooks` |
| `getGuildWelcomeScreen(guild_id)` | `GET /guilds/{guild_id}/welcome-screen` |
| `updateGuildWelcomeScreen(guild_id, body, reason)` | `PATCH /guilds/{guild_id}/welcome-screen` |
| `getGuildWidgetSettings(guild_id)` | `GET /guilds/{guild_id}/widget` |
| `updateGuildWidgetSettings(guild_id, body, reason)` | `PATCH /guilds/{guild_id}/widget` |
| `getGuildWidget(guild_id)` | `GET /guilds/{guild_id}/widget.json` |
| `getGuildWidgetPng(guild_id, query)` | `GET /guilds/{guild_id}/widget.png` |
| `createInteractionResponse(interaction_id, interaction_token, body, files, query, reason)` | `POST /interactions/{interaction_id}/{interaction_token}/callback` |
| `inviteResolve(code, query)` | `GET /invites/{code}` |
| `inviteRevoke(code, reason)` | `DELETE /invites/{code}` |
| `getInviteTargetUsers(code)` | `GET /invites/{code}/target-users` |
| `updateInviteTargetUsers(code, body, reason)` | `PUT /invites/{code}/target-users` |
| `bulkAddInviteTargetUsers(code, body, reason)` | `POST /invites/{code}/target-users/bulk-add` |
| `bulkRemoveInviteTargetUsers(code, body, reason)` | `POST /invites/{code}/target-users/bulk-delete` |
| `getInviteTargetUsersJobStatus(code)` | `GET /invites/{code}/target-users/job-status` |
| `addInviteTargetUser(code, user_id, reason)` | `PUT /invites/{code}/target-users/{user_id}` |
| `removeInviteTargetUser(code, user_id, reason)` | `DELETE /invites/{code}/target-users/{user_id}` |
| `createLobby(body, reason)` | `POST /lobbies` |
| `createOrJoinLobby(body, reason)` | `PUT /lobbies` |
| `getLobby(lobby_id)` | `GET /lobbies/{lobby_id}` |
| `editLobby(lobby_id, body, reason)` | `PATCH /lobbies/{lobby_id}` |
| `deleteLobby(lobby_id, reason)` | `DELETE /lobbies/{lobby_id}` |
| `editLobbyChannelLink(lobby_id, body, reason)` | `PATCH /lobbies/{lobby_id}/channel-linking` |
| `leaveLobby(lobby_id, reason)` | `DELETE /lobbies/{lobby_id}/members/@me` |
| `createLinkedLobbyGuildInviteForSelf(lobby_id, reason)` | `POST /lobbies/{lobby_id}/members/@me/invites` |
| `bulkUpdateLobbyMembers(lobby_id, body, reason)` | `POST /lobbies/{lobby_id}/members/bulk` |
| `addLobbyMember(lobby_id, user_id, body, reason)` | `PUT /lobbies/{lobby_id}/members/{user_id}` |
| `deleteLobbyMember(lobby_id, user_id, reason)` | `DELETE /lobbies/{lobby_id}/members/{user_id}` |
| `createLinkedLobbyGuildInviteForUser(lobby_id, user_id, reason)` | `POST /lobbies/{lobby_id}/members/{user_id}/invites` |
| `getLobbyMessages(lobby_id, query)` | `GET /lobbies/{lobby_id}/messages` |
| `createLobbyMessage(lobby_id, body, files, reason)` | `POST /lobbies/{lobby_id}/messages` |
| `updateLobbyMessageExternalModerationMetadata(lobby_id, message_id, body, files, reason)` | `PUT /lobbies/{lobby_id}/messages/{message_id}/moderation-metadata` |
| `getMyOauth2Authorization()` | `GET /oauth2/@me` |
| `getMyOauth2Application()` | `GET /oauth2/applications/@me` |
| `getPublicKeys()` | `GET /oauth2/keys` |
| `getOpenidConnectUserinfo()` | `GET /oauth2/userinfo` |
| `updateUserMessageExternalModerationMetadata(user_id_1, user_id_2, message_id, body, files, reason)` | `PUT /partner-sdk/dms/{user_id_1}/{user_id_2}/messages/{message_id}/moderation-metadata` |
| `partnerSdkUnmergeProvisionalAccount(body, reason)` | `POST /partner-sdk/provisional-accounts/unmerge` |
| `botPartnerSdkUnmergeProvisionalAccount(body, reason)` | `POST /partner-sdk/provisional-accounts/unmerge/bot` |
| `partnerSdkToken(body, reason)` | `POST /partner-sdk/token` |
| `botPartnerSdkToken(body, reason)` | `POST /partner-sdk/token/bot` |
| `getSkuSubscriptions(sku_id, query)` | `GET /skus/{sku_id}/subscriptions` |
| `getSkuSubscription(sku_id, subscription_id, query)` | `GET /skus/{sku_id}/subscriptions/{subscription_id}` |
| `getSoundboardDefaultSounds()` | `GET /soundboard-default-sounds` |
| `createStageInstance(body, reason)` | `POST /stage-instances` |
| `getStageInstance(channel_id)` | `GET /stage-instances/{channel_id}` |
| `updateStageInstance(channel_id, body, reason)` | `PATCH /stage-instances/{channel_id}` |
| `deleteStageInstance(channel_id, reason)` | `DELETE /stage-instances/{channel_id}` |
| `listStickerPacks()` | `GET /sticker-packs` |
| `getStickerPack(pack_id)` | `GET /sticker-packs/{pack_id}` |
| `getSticker(sticker_id)` | `GET /stickers/{sticker_id}` |
| `getMyUser()` | `GET /users/@me` |
| `updateMyUser(body, reason)` | `PATCH /users/@me` |
| `getCurrentUserApplicationEntitlements(application_id, query)` | `GET /users/@me/applications/{application_id}/entitlements` |
| `getApplicationUserRoleConnection(application_id)` | `GET /users/@me/applications/{application_id}/role-connection` |
| `updateApplicationUserRoleConnection(application_id, body, reason)` | `PUT /users/@me/applications/{application_id}/role-connection` |
| `deleteApplicationUserRoleConnection(application_id, reason)` | `DELETE /users/@me/applications/{application_id}/role-connection` |
| `createDm(body, reason)` | `POST /users/@me/channels` |
| `listMyConnections()` | `GET /users/@me/connections` |
| `listMyGuilds(query)` | `GET /users/@me/guilds` |
| `leaveGuild(guild_id, reason)` | `DELETE /users/@me/guilds/{guild_id}` |
| `getMyGuildMember(guild_id)` | `GET /users/@me/guilds/{guild_id}/member` |
| `getUser(user_id)` | `GET /users/{user_id}` |
| `listVoiceRegions()` | `GET /voice/regions` |
| `getWebhook(webhook_id)` | `GET /webhooks/{webhook_id}` |
| `updateWebhook(webhook_id, body, reason)` | `PATCH /webhooks/{webhook_id}` |
| `deleteWebhook(webhook_id, reason)` | `DELETE /webhooks/{webhook_id}` |
| `getWebhookByToken(webhook_id, webhook_token)` | `GET /webhooks/{webhook_id}/{webhook_token}` |
| `executeWebhook(webhook_id, webhook_token, body, files, query, reason)` | `POST /webhooks/{webhook_id}/{webhook_token}` |
| `updateWebhookByToken(webhook_id, webhook_token, body, reason)` | `PATCH /webhooks/{webhook_id}/{webhook_token}` |
| `deleteWebhookByToken(webhook_id, webhook_token, reason)` | `DELETE /webhooks/{webhook_id}/{webhook_token}` |
| `executeGithubCompatibleWebhook(webhook_id, webhook_token, body, query, reason)` | `POST /webhooks/{webhook_id}/{webhook_token}/github` |
| `getOriginalWebhookMessage(webhook_id, webhook_token, query)` | `GET /webhooks/{webhook_id}/{webhook_token}/messages/@original` |
| `updateOriginalWebhookMessage(webhook_id, webhook_token, body, files, query, reason)` | `PATCH /webhooks/{webhook_id}/{webhook_token}/messages/@original` |
| `deleteOriginalWebhookMessage(webhook_id, webhook_token, query, reason)` | `DELETE /webhooks/{webhook_id}/{webhook_token}/messages/@original` |
| `getWebhookMessage(webhook_id, webhook_token, message_id, query)` | `GET /webhooks/{webhook_id}/{webhook_token}/messages/{message_id}` |
| `updateWebhookMessage(webhook_id, webhook_token, message_id, body, files, query, reason)` | `PATCH /webhooks/{webhook_id}/{webhook_token}/messages/{message_id}` |
| `deleteWebhookMessage(webhook_id, webhook_token, message_id, query, reason)` | `DELETE /webhooks/{webhook_id}/{webhook_token}/messages/{message_id}` |
| `executeSlackCompatibleWebhook(webhook_id, webhook_token, body, files, query, reason)` | `POST /webhooks/{webhook_id}/{webhook_token}/slack` |
