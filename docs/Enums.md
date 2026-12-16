# Enums

Access them with `discordia.enums.name.key`. Calling an enum with a key or a value, like `enums.status('idle')`, checks it and returns the value.

## actionType

| Name | Value |
|---|---|
| applicationAuthorized | `APPLICATION_AUTHORIZED` |
| applicationCommandPermissionsUpdate | `APPLICATION_COMMAND_PERMISSIONS_UPDATE` |
| applicationDeauthorized | `APPLICATION_DEAUTHORIZED` |
| autoModerationActionExecution | `AUTO_MODERATION_ACTION_EXECUTION` |
| autoModerationRuleCreate | `AUTO_MODERATION_RULE_CREATE` |
| autoModerationRuleDelete | `AUTO_MODERATION_RULE_DELETE` |
| autoModerationRuleUpdate | `AUTO_MODERATION_RULE_UPDATE` |
| channelCreate | `CHANNEL_CREATE` |
| channelDelete | `CHANNEL_DELETE` |
| channelPinsUpdate | `CHANNEL_PINS_UPDATE` |
| channelUpdate | `CHANNEL_UPDATE` |
| entitlementCreate | `ENTITLEMENT_CREATE` |
| entitlementDelete | `ENTITLEMENT_DELETE` |
| entitlementUpdate | `ENTITLEMENT_UPDATE` |
| gameDirectMessageCreate | `GAME_DIRECT_MESSAGE_CREATE` |
| gameDirectMessageDelete | `GAME_DIRECT_MESSAGE_DELETE` |
| gameDirectMessageUpdate | `GAME_DIRECT_MESSAGE_UPDATE` |
| guildAuditLogEntryCreate | `GUILD_AUDIT_LOG_ENTRY_CREATE` |
| guildBanAdd | `GUILD_BAN_ADD` |
| guildBanRemove | `GUILD_BAN_REMOVE` |
| guildCreate | `GUILD_CREATE` |
| guildDelete | `GUILD_DELETE` |
| guildEmojisUpdate | `GUILD_EMOJIS_UPDATE` |
| guildIntegrationsUpdate | `GUILD_INTEGRATIONS_UPDATE` |
| guildMembersChunk | `GUILD_MEMBERS_CHUNK` |
| guildMemberAdd | `GUILD_MEMBER_ADD` |
| guildMemberRemove | `GUILD_MEMBER_REMOVE` |
| guildMemberUpdate | `GUILD_MEMBER_UPDATE` |
| guildRoleCreate | `GUILD_ROLE_CREATE` |
| guildRoleDelete | `GUILD_ROLE_DELETE` |
| guildRoleUpdate | `GUILD_ROLE_UPDATE` |
| guildScheduledEventCreate | `GUILD_SCHEDULED_EVENT_CREATE` |
| guildScheduledEventDelete | `GUILD_SCHEDULED_EVENT_DELETE` |
| guildScheduledEventUpdate | `GUILD_SCHEDULED_EVENT_UPDATE` |
| guildScheduledEventUserAdd | `GUILD_SCHEDULED_EVENT_USER_ADD` |
| guildScheduledEventUserRemove | `GUILD_SCHEDULED_EVENT_USER_REMOVE` |
| guildSoundboardSoundsUpdate | `GUILD_SOUNDBOARD_SOUNDS_UPDATE` |
| guildSoundboardSoundCreate | `GUILD_SOUNDBOARD_SOUND_CREATE` |
| guildSoundboardSoundDelete | `GUILD_SOUNDBOARD_SOUND_DELETE` |
| guildSoundboardSoundUpdate | `GUILD_SOUNDBOARD_SOUND_UPDATE` |
| guildStickersUpdate | `GUILD_STICKERS_UPDATE` |
| guildUpdate | `GUILD_UPDATE` |
| integrationCreate | `INTEGRATION_CREATE` |
| integrationDelete | `INTEGRATION_DELETE` |
| integrationUpdate | `INTEGRATION_UPDATE` |
| interactionCreate | `INTERACTION_CREATE` |
| inviteCreate | `INVITE_CREATE` |
| inviteDelete | `INVITE_DELETE` |
| lobbyMessageCreate | `LOBBY_MESSAGE_CREATE` |
| lobbyMessageDelete | `LOBBY_MESSAGE_DELETE` |
| lobbyMessageUpdate | `LOBBY_MESSAGE_UPDATE` |
| messageCreate | `MESSAGE_CREATE` |
| messageDelete | `MESSAGE_DELETE` |
| messageDeleteBulk | `MESSAGE_DELETE_BULK` |
| messageReactionAdd | `MESSAGE_REACTION_ADD` |
| messageReactionRemove | `MESSAGE_REACTION_REMOVE` |
| messageReactionRemoveAll | `MESSAGE_REACTION_REMOVE_ALL` |
| messageReactionRemoveEmoji | `MESSAGE_REACTION_REMOVE_EMOJI` |
| messageUpdate | `MESSAGE_UPDATE` |
| presenceUpdate | `PRESENCE_UPDATE` |
| questUserEnrollment | `QUEST_USER_ENROLLMENT` |
| rateLimited | `RATE_LIMITED` |
| ready | `READY` |
| resumed | `RESUMED` |
| stageInstanceCreate | `STAGE_INSTANCE_CREATE` |
| stageInstanceDelete | `STAGE_INSTANCE_DELETE` |
| stageInstanceUpdate | `STAGE_INSTANCE_UPDATE` |
| threadCreate | `THREAD_CREATE` |
| threadDelete | `THREAD_DELETE` |
| threadListSync | `THREAD_LIST_SYNC` |
| threadMembersUpdate | `THREAD_MEMBERS_UPDATE` |
| threadMemberUpdate | `THREAD_MEMBER_UPDATE` |
| threadUpdate | `THREAD_UPDATE` |
| typingStart | `TYPING_START` |
| userUpdate | `USER_UPDATE` |
| voiceChannelStatusUpdate | `VOICE_CHANNEL_STATUS_UPDATE` |
| voiceServerUpdate | `VOICE_SERVER_UPDATE` |
| voiceStateUpdate | `VOICE_STATE_UPDATE` |
| webhooksUpdate | `WEBHOOKS_UPDATE` |

## activityActionType

| Name | Value |
|---|---|
| join | 1 |
| spectate | 2 |
| listen | 3 |
| joinRequest | 5 |
| streamRequest | 6 |

## activityType

| Name | Value |
|---|---|
| playing | 0 |
| streaming | 1 |
| listening | 2 |
| watching | 3 |
| custom | 4 |
| competing | 5 |

## afkTimeout

| Name | Value |
|---|---|
| oneMinute | 60 |
| fiveMinutes | 300 |
| fifteenMinutes | 900 |
| thirtyMinutes | 1800 |
| oneHour | 3600 |

## allowedMentionType

| Name | Value |
|---|---|
| everyone | `everyone` |
| roles | `roles` |
| users | `users` |

## applicationCommandHandler

| Name | Value |
|---|---|
| appHandler | 1 |
| discordLaunchActivity | 2 |

## applicationCommandOptionType

| Name | Value |
|---|---|
| subCommand | 1 |
| subCommandGroup | 2 |
| string | 3 |
| integer | 4 |
| boolean | 5 |
| user | 6 |
| channel | 7 |
| role | 8 |
| mentionable | 9 |
| number | 10 |
| attachment | 11 |

## applicationCommandPermissionType

| Name | Value |
|---|---|
| role | 1 |
| user | 2 |
| channel | 3 |

## applicationCommandType

| Name | Value |
|---|---|
| chat | 1 |
| user | 2 |
| message | 3 |
| primaryEntryPoint | 4 |

## applicationEventWebhooksStatus

| Name | Value |
|---|---|
| disabled | 1 |
| enabled | 2 |
| disabledByDiscord | 3 |

## applicationExplicitContentFilterType

| Name | Value |
|---|---|
| inherit | 0 |
| always | 1 |

## applicationIdentityProviderAuthType

| Name | Value |
|---|---|
| appleIdToken | `APPLE_ID_TOKEN` |
| discordBotIssuedAccessToken | `DISCORD_BOT_ISSUED_ACCESS_TOKEN` |
| epicOnlineServicesAccessToken | `EPIC_ONLINE_SERVICES_ACCESS_TOKEN` |
| epicOnlineServicesIdToken | `EPIC_ONLINE_SERVICES_ID_TOKEN` |
| oidc | `OIDC` |
| playstationNetworkIdToken | `PLAYSTATION_NETWORK_ID_TOKEN` |
| steamSessionTicket | `STEAM_SESSION_TICKET` |
| unityServicesIdToken | `UNITY_SERVICES_ID_TOKEN` |

## applicationIntegrationType

| Name | Value |
|---|---|
| guildInstall | 0 |
| userInstall | 1 |

## applicationType

| Name | Value |
|---|---|
| guildRoleSubscriptions | 4 |

## auditLogActionType

| Name | Value |
|---|---|
| guildUpdate | 1 |
| channelCreate | 10 |
| channelUpdate | 11 |
| channelDelete | 12 |
| channelOverwriteCreate | 13 |
| channelOverwriteUpdate | 14 |
| channelOverwriteDelete | 15 |
| channelPositionUpdate | 16 |
| memberKick | 20 |
| memberPrune | 21 |
| memberBanAdd | 22 |
| memberBanRemove | 23 |
| memberUpdate | 24 |
| memberRoleUpdate | 25 |
| memberMove | 26 |
| memberDisconnect | 27 |
| botAdd | 28 |
| roleCreate | 30 |
| roleUpdate | 31 |
| roleDelete | 32 |
| rolePositionUpdate | 33 |
| inviteCreate | 40 |
| inviteUpdate | 41 |
| inviteDelete | 42 |
| webhookCreate | 50 |
| webhookUpdate | 51 |
| webhookDelete | 52 |
| emojiCreate | 60 |
| emojiUpdate | 61 |
| emojiDelete | 62 |
| messageDelete | 72 |
| messageBulkDelete | 73 |
| messagePin | 74 |
| messageUnpin | 75 |
| integrationCreate | 80 |
| integrationUpdate | 81 |
| integrationDelete | 82 |
| stageInstanceCreate | 83 |
| stageInstanceUpdate | 84 |
| stageInstanceDelete | 85 |
| stickerCreate | 90 |
| stickerUpdate | 91 |
| stickerDelete | 92 |
| guildScheduledEventCreate | 100 |
| guildScheduledEventUpdate | 101 |
| guildScheduledEventDelete | 102 |
| threadCreate | 110 |
| threadUpdate | 111 |
| threadDelete | 112 |
| applicationCommandPermissionUpdate | 121 |
| soundboardSoundCreate | 130 |
| soundboardSoundUpdate | 131 |
| soundboardSoundDelete | 132 |
| autoModerationRuleCreate | 140 |
| autoModerationRuleUpdate | 141 |
| autoModerationRuleDelete | 142 |
| autoModerationBlockMessage | 143 |
| autoModerationFlagToChannel | 144 |
| autoModerationUserCommDisabled | 145 |
| autoModerationQuarantineUser | 146 |
| creatorMonetizationRequestCreated | 150 |
| creatorMonetizationTermsAccepted | 151 |
| onboardingPromptCreate | 163 |
| onboardingPromptUpdate | 164 |
| onboardingPromptDelete | 165 |
| onboardingCreate | 166 |
| onboardingUpdate | 167 |
| guildHomeFeatureItem | 171 |
| guildHomeRemoveItem | 172 |
| harmfulLinksBlockedMessage | 180 |
| homeSettingsCreate | 190 |
| homeSettingsUpdate | 191 |
| voiceChannelStatusCreate | 192 |
| voiceChannelStatusDelete | 193 |
| guildScheduledEventExceptionCreate | 200 |
| guildScheduledEventExceptionUpdate | 201 |
| guildScheduledEventExceptionDelete | 202 |
| guildProfileUpdate | 211 |

## authorType

| Name | Value |
|---|---|
| noBot | `-bot` |
| noUser | `-user` |
| noWebhook | `-webhook` |
| bot | `bot` |
| user | `user` |
| webhook | `webhook` |

## automodActionType

| Name | Value |
|---|---|
| blockMessage | 1 |
| flagToChannel | 2 |
| userCommunicationDisabled | 3 |
| quarantineUser | 4 |

## automodEventType

| Name | Value |
|---|---|
| messageSend | 1 |
| guildMemberJoinOrUpdate | 2 |

## automodKeywordPresetType

| Name | Value |
|---|---|
| profanity | 1 |
| sexualContent | 2 |
| slurs | 3 |

## automodTriggerType

| Name | Value |
|---|---|
| keyword | 1 |
| mlSpam | 3 |
| defaultKeywordList | 4 |
| mentionSpam | 5 |
| userProfile | 6 |

## buttonStyleType

| Name | Value |
|---|---|
| primary | 1 |
| secondary | 2 |
| success | 3 |
| danger | 4 |
| link | 5 |
| premium | 6 |

## channelPermissionOverwrite

| Name | Value |
|---|---|
| role | 0 |
| member | 1 |

## channelType

| Name | Value |
|---|---|
| guildText | 0 |
| dm | 1 |
| guildVoice | 2 |
| groupDm | 3 |
| guildCategory | 4 |
| guildAnnouncement | 5 |
| announcementThread | 10 |
| publicThread | 11 |
| privateThread | 12 |
| guildStageVoice | 13 |
| guildDirectory | 14 |
| guildForum | 15 |

## connectedAccountProvider

| Name | Value |
|---|---|
| battlenet | `battlenet` |
| bluesky | `bluesky` |
| bungie | `bungie` |
| domain | `domain` |
| ebay | `ebay` |
| epicGames | `epicgames` |
| facebook | `facebook` |
| github | `github` |
| instagram | `instagram` |
| leagueOfLegends | `leagueoflegends` |
| letterboxd | `letterboxd` |
| mastodon | `mastodon` |
| paypal | `paypal` |
| playstation | `playstation` |
| reddit | `reddit` |
| riotGames | `riotgames` |
| roblox | `roblox` |
| skype | `skype` |
| spotify | `spotify` |
| steam | `steam` |
| tiktok | `tiktok` |
| twitch | `twitch` |
| twitter | `twitter` |
| xbox | `xbox` |
| youtube | `youtube` |

## connectedAccountVisibility

| Name | Value |
|---|---|
| none | 0 |
| everyone | 1 |

## embeddedActivityLocationKind

| Name | Value |
|---|---|
| guildChannel | `gc` |
| party | `party` |
| privateChannel | `pc` |

## entitlementOwnerType

| Name | Value |
|---|---|
| guild | 1 |
| user | 2 |

## entitlementTenantFulfillmentStatusResponse

| Name | Value |
|---|---|
| unknown | 0 |
| fulfillmentNotNeeded | 1 |
| fulfillmentNeeded | 2 |
| fulfilled | 3 |
| fulfillmentFailed | 4 |
| unfulfillmentNeeded | 5 |
| unfulfilled | 6 |
| unfulfillmentFailed | 7 |

## entitlementType

| Name | Value |
|---|---|
| applicationSubscription | 8 |
| questReward | 10 |

## forumLayout

| Name | Value |
|---|---|
| default | 0 |
| list | 1 |
| grid | 2 |

## gatewayIntent

| Name | Value |
|---|---|
| guilds | 1 |
| guildMembers | 2 |
| guildModeration | 4 |
| guildExpressions | 8 |
| guildIntegrations | 16 |
| guildWebhooks | 32 |
| guildInvites | 64 |
| guildVoiceStates | 128 |
| guildPresences | 256 |
| guildMessages | 512 |
| guildMessageReactions | 1024 |
| guildMessageTyping | 2048 |
| directMessages | 4096 |
| directMessageReactions | 8192 |
| directMessageTyping | 16384 |
| messageContent | 32768 |
| guildScheduledEvents | 65536 |
| autoModerationConfiguration | 1048576 |
| autoModerationExecution | 2097152 |
| guildMessagePolls | 16777216 |
| directMessagePolls | 33554432 |

## guildExplicitContentFilterType

| Name | Value |
|---|---|
| disabled | 0 |
| membersWithoutRoles | 1 |
| allMembers | 2 |

## guildFeature

| Name | Value |
|---|---|
| animatedBanner | `ANIMATED_BANNER` |
| animatedIcon | `ANIMATED_ICON` |
| applicationCommandPermissionsV2 | `APPLICATION_COMMAND_PERMISSIONS_V2` |
| autoModeration | `AUTO_MODERATION` |
| banner | `BANNER` |
| community | `COMMUNITY` |
| creatorMonetizableProvisional | `CREATOR_MONETIZABLE_PROVISIONAL` |
| creatorStorePage | `CREATOR_STORE_PAGE` |
| developerSupportServer | `DEVELOPER_SUPPORT_SERVER` |
| discoverable | `DISCOVERABLE` |
| featurable | `FEATURABLE` |
| invitesDisabled | `INVITES_DISABLED` |
| inviteSplash | `INVITE_SPLASH` |
| memberVerificationGateEnabled | `MEMBER_VERIFICATION_GATE_ENABLED` |
| moreStickers | `MORE_STICKERS` |
| news | `NEWS` |
| officialGameGuild | `OFFICIAL_GAME_GUILD` |
| partnered | `PARTNERED` |
| previewEnabled | `PREVIEW_ENABLED` |
| pruneRequiresAdmin | `PRUNE_REQUIRES_ADMIN` |
| raidAlertsDisabled | `RAID_ALERTS_DISABLED` |
| roleIcons | `ROLE_ICONS` |
| roleSubscriptionsAvailableForPurchase | `ROLE_SUBSCRIPTIONS_AVAILABLE_FOR_PURCHASE` |
| roleSubscriptionsEnabled | `ROLE_SUBSCRIPTIONS_ENABLED` |
| ticketedEventsEnabled | `TICKETED_EVENTS_ENABLED` |
| vanityUrl | `VANITY_URL` |
| verified | `VERIFIED` |
| vipRegions | `VIP_REGIONS` |
| welcomeScreenEnabled | `WELCOME_SCREEN_ENABLED` |

## guildJoinRequestApplicationStatus

| Name | Value |
|---|---|
| approved | `APPROVED` |
| rejected | `REJECTED` |
| started | `STARTED` |
| submitted | `SUBMITTED` |

## guildMFALevel

| Name | Value |
|---|---|
| none | 0 |
| elevated | 1 |

## guildMemberVerificationFormFieldType

| Name | Value |
|---|---|
| multipleChoice | `MULTIPLE_CHOICE` |
| paragraph | `PARAGRAPH` |
| terms | `TERMS` |
| textInput | `TEXT_INPUT` |

## guildNSFWContentLevel

| Name | Value |
|---|---|
| default | 0 |
| explicit | 1 |
| safe | 2 |
| ageRestricted | 3 |

## guildOnboardingMode

| Name | Value |
|---|---|
| onboardingDefault | 0 |
| onboardingAdvanced | 1 |

## guildScheduledEventEntityType

| Name | Value |
|---|---|
| none | 0 |
| stageInstance | 1 |
| voice | 2 |
| external | 3 |

## guildScheduledEventPrivacyLevel

| Name | Value |
|---|---|
| guildOnly | 2 |

## guildScheduledEventStatus

| Name | Value |
|---|---|
| scheduled | 1 |
| active | 2 |
| completed | 3 |
| canceled | 4 |

## guildScheduledEventUserResponse

| Name | Value |
|---|---|
| uninterested | 0 |
| interested | 1 |

## hasOption

| Name | Value |
|---|---|
| noEmbed | `-embed` |
| noFile | `-file` |
| noImage | `-image` |
| noLink | `-link` |
| noPoll | `-poll` |
| noSnapshot | `-snapshot` |
| noSound | `-sound` |
| noSticker | `-sticker` |
| noVideo | `-video` |
| embed | `embed` |
| file | `file` |
| image | `image` |
| link | `link` |
| poll | `poll` |
| snapshot | `snapshot` |
| sound | `sound` |
| sticker | `sticker` |
| video | `video` |

## integrationExpireBehaviorType

| Name | Value |
|---|---|
| removeRole | 0 |
| kick | 1 |

## integrationExpireGracePeriodType

| Name | Value |
|---|---|
| oneDay | 1 |
| threeDays | 3 |
| sevenDays | 7 |
| fourteenDays | 14 |
| thirtyDays | 30 |

## integrationType

| Name | Value |
|---|---|
| discord | `discord` |
| guildSubscription | `guild_subscription` |
| twitch | `twitch` |
| youtube | `youtube` |

## interactionCallbackType

| Name | Value |
|---|---|
| pong | 1 |
| channelMessageWithSource | 4 |
| deferredChannelMessageWithSource | 5 |
| deferredUpdateMessage | 6 |
| updateMessage | 7 |
| applicationCommandAutocompleteResult | 8 |
| modal | 9 |
| launchActivity | 12 |
| socialLayerSkuPurchaseEligibility | 13 |

## interactionContextType

| Name | Value |
|---|---|
| guild | 0 |
| botDm | 1 |
| privateChannel | 2 |

## interactionType

| Name | Value |
|---|---|
| ping | 1 |
| applicationCommand | 2 |
| messageComponent | 3 |
| applicationCommandAutocomplete | 4 |
| modalSubmit | 5 |
| socialLayerSkuPurchaseEligibility | 6 |

## inviteTargetType

| Name | Value |
|---|---|
| stream | 1 |
| embeddedApplication | 2 |
| roleSubscriptionsPurchase | 3 |

## inviteType

| Name | Value |
|---|---|
| guild | 0 |
| groupDm | 1 |
| friend | 2 |

## locale

| Name | Value |
|---|---|
| ar | `ar` |
| bg | `bg` |
| cs | `cs` |
| da | `da` |
| de | `de` |
| el | `el` |
| enGb | `en-GB` |
| enUs | `en-US` |
| es419 | `es-419` |
| esEs | `es-ES` |
| fi | `fi` |
| fr | `fr` |
| he | `he` |
| hi | `hi` |
| hr | `hr` |
| hu | `hu` |
| id | `id` |
| it | `it` |
| ja | `ja` |
| ko | `ko` |
| lt | `lt` |
| nl | `nl` |
| no | `no` |
| pl | `pl` |
| ptBr | `pt-BR` |
| ro | `ro` |
| ru | `ru` |
| svSe | `sv-SE` |
| th | `th` |
| tr | `tr` |
| uk | `uk` |
| vi | `vi` |
| zhCn | `zh-CN` |
| zhTw | `zh-TW` |

## logLevel

| Name | Value |
|---|---|
| none | 0 |
| critical | 1 |
| error | 2 |
| warning | 3 |
| info | 4 |
| debug | 5 |

## messageComponentSeparatorSpacingSize

| Name | Value |
|---|---|
| small | 1 |
| large | 2 |

## messageComponentType

| Name | Value |
|---|---|
| actionRow | 1 |
| button | 2 |
| stringSelect | 3 |
| textInput | 4 |
| userSelect | 5 |
| roleSelect | 6 |
| mentionableSelect | 7 |
| channelSelect | 8 |
| section | 9 |
| textDisplay | 10 |
| thumbnail | 11 |
| mediaGallery | 12 |
| file | 13 |
| separator | 14 |
| container | 17 |
| label | 18 |
| fileUpload | 19 |
| radioGroup | 21 |
| checkboxGroup | 22 |
| checkbox | 23 |

## messageFlag

| Name | Value |
|---|---|
| crossposted | 1 |
| isCrosspost | 2 |
| suppressEmbeds | 4 |
| sourceMessageDeleted | 8 |
| urgent | 16 |
| hasThread | 32 |
| ephemeral | 64 |
| loading | 128 |
| failedToMentionSomeRolesInThread | 256 |
| suppressNotifications | 4096 |
| isVoiceMessage | 8192 |
| hasSnapshot | 16384 |
| isComponentsV2 | 32768 |

## messageReferenceType

| Name | Value |
|---|---|
| default | 0 |

## messageShareCustomUserThemeBaseTheme

| Name | Value |
|---|---|
| unset | 0 |
| dark | 1 |
| light | 2 |
| darker | 3 |
| midnight | 4 |

## messageType

| Name | Value |
|---|---|
| default | 0 |
| recipientAdd | 1 |
| recipientRemove | 2 |
| call | 3 |
| channelNameChange | 4 |
| channelIconChange | 5 |
| channelPinnedMessage | 6 |
| userJoin | 7 |
| guildBoost | 8 |
| guildBoostTier1 | 9 |
| guildBoostTier2 | 10 |
| guildBoostTier3 | 11 |
| channelFollowAdd | 12 |
| guildDiscoveryDisqualified | 14 |
| guildDiscoveryRequalified | 15 |
| guildDiscoveryGracePeriodInitialWarning | 16 |
| guildDiscoveryGracePeriodFinalWarning | 17 |
| threadCreated | 18 |
| reply | 19 |
| chatInputCommand | 20 |
| threadStarterMessage | 21 |
| guildInviteReminder | 22 |
| contextMenuCommand | 23 |
| autoModerationAction | 24 |
| roleSubscriptionPurchase | 25 |
| interactionPremiumUpsell | 26 |
| stageStart | 27 |
| stageEnd | 28 |
| stageSpeaker | 29 |
| stageTopic | 31 |
| guildApplicationPremiumSubscription | 32 |
| guildIncidentAlertModeEnabled | 36 |
| guildIncidentAlertModeDisabled | 37 |
| guildIncidentReportRaid | 38 |
| guildIncidentReportFalseAlarm | 39 |
| pollResult | 46 |
| hdStreamingUpgraded | 55 |

## metadataItemType

| Name | Value |
|---|---|
| integerLessThanEqual | 1 |
| integerGreaterThanEqual | 2 |
| integerEqual | 3 |
| integerNotEqual | 4 |
| datetimeLessThanEqual | 5 |
| datetimeGreaterThanEqual | 6 |
| booleanEqual | 7 |
| booleanNotEqual | 8 |

## nameplatePalette

| Name | Value |
|---|---|
| berry | `berry` |
| black | `black` |
| bubbleGum | `bubble_gum` |
| clover | `clover` |
| cobalt | `cobalt` |
| crimson | `crimson` |
| forest | `forest` |
| lemon | `lemon` |
| sky | `sky` |
| teal | `teal` |
| violet | `violet` |
| white | `white` |

## newMemberActionType

| Name | Value |
|---|---|
| view | 0 |
| talk | 1 |

## oauth2Scope

| Name | Value |
|---|---|
| activitiesInvitesWrite | `activities.invites.write` |
| activitiesRead | `activities.read` |
| activitiesWrite | `activities.write` |
| applicationsBuildsRead | `applications.builds.read` |
| applicationsBuildsUpload | `applications.builds.upload` |
| applicationsCommands | `applications.commands` |
| applicationsCommandsPermissionsUpdate | `applications.commands.permissions.update` |
| applicationsCommandsUpdate | `applications.commands.update` |
| applicationsEntitlements | `applications.entitlements` |
| applicationsStoreUpdate | `applications.store.update` |
| bot | `bot` |
| connections | `connections` |
| dmChannelsRead | `dm_channels.read` |
| email | `email` |
| gdmJoin | `gdm.join` |
| guilds | `guilds` |
| guildsJoin | `guilds.join` |
| guildsMembersRead | `guilds.members.read` |
| identify | `identify` |
| messagesRead | `messages.read` |
| openid | `openid` |
| relationshipsRead | `relationships.read` |
| roleConnectionsWrite | `role_connections.write` |
| rpc | `rpc` |
| rpcActivitiesWrite | `rpc.activities.write` |
| rpcNotificationsRead | `rpc.notifications.read` |
| rpcScreenshareRead | `rpc.screenshare.read` |
| rpcScreenshareWrite | `rpc.screenshare.write` |
| rpcVideoRead | `rpc.video.read` |
| rpcVideoWrite | `rpc.video.write` |
| rpcVoiceRead | `rpc.voice.read` |
| rpcVoiceWrite | `rpc.voice.write` |
| voice | `voice` |
| webhookIncoming | `webhook.incoming` |

## onboardingPromptType

| Name | Value |
|---|---|
| multipleChoice | 0 |
| dropdown | 1 |

## permission

| Name | Value |
|---|---|
| createInstantInvite | 1 |
| kickMembers | 2 |
| banMembers | 4 |
| administrator | 8 |
| manageChannels | 16 |
| manageGuild | 32 |
| addReactions | 64 |
| viewAuditLog | 128 |
| prioritySpeaker | 256 |
| stream | 512 |
| viewChannel | 1024 |
| sendMessages | 2048 |
| sendTtsMessages | 4096 |
| manageMessages | 8192 |
| embedLinks | 16384 |
| attachFiles | 32768 |
| readMessageHistory | 65536 |
| mentionEveryone | 131072 |
| useExternalEmojis | 262144 |
| viewGuildInsights | 524288 |
| connect | 1048576 |
| speak | 2097152 |
| muteMembers | 4194304 |
| deafenMembers | 8388608 |
| moveMembers | 16777216 |
| useVad | 33554432 |
| changeNickname | 67108864 |
| manageNicknames | 134217728 |
| manageRoles | 268435456 |
| manageWebhooks | 536870912 |
| manageGuildExpressions | 1073741824 |
| useApplicationCommands | 2147483648 |
| requestToSpeak | 4294967296 |
| manageEvents | 8589934592 |
| manageThreads | 17179869184 |
| createPublicThreads | 34359738368 |
| createPrivateThreads | 68719476736 |
| useExternalStickers | 137438953472 |
| sendMessagesInThreads | 274877906944 |
| useEmbeddedActivities | 549755813888 |
| moderateMembers | 1099511627776 |
| viewCreatorMonetizationAnalytics | 2199023255552 |
| useSoundboard | 4398046511104 |
| createGuildExpressions | 8796093022208 |
| createEvents | 17592186044416 |
| useExternalSounds | 35184372088832 |
| sendVoiceMessages | 70368744177664 |
| setVoiceChannelStatus | 281474976710656 |
| sendPolls | 562949953421312 |
| useExternalApps | 1125899906842624 |
| pinMessages | 2251799813685248 |
| bypassSlowmode | 4503599627370496 |

## pollLayoutType

| Name | Value |
|---|---|
| default | 1 |

## premiumGuildTier

| Name | Value |
|---|---|
| none | 0 |
| tier1 | 1 |
| tier2 | 2 |
| tier3 | 3 |

## premiumType

| Name | Value |
|---|---|
| none | 0 |
| tier1 | 1 |
| tier2 | 2 |
| tier0 | 3 |

## purchaseType

| Name | Value |
|---|---|
| guildProduct | 0 |

## reactionType

| Name | Value |
|---|---|
| normal | 0 |
| burst | 1 |

## recurrenceRuleFrequency

| Name | Value |
|---|---|
| yearly | 0 |
| monthly | 1 |
| weekly | 2 |
| daily | 3 |

## recurrenceRuleMonth

| Name | Value |
|---|---|
| january | 1 |
| february | 2 |
| march | 3 |
| april | 4 |
| may | 5 |
| june | 6 |
| july | 7 |
| august | 8 |
| september | 9 |
| october | 10 |
| november | 11 |
| december | 12 |

## recurrenceRuleWeekday

| Name | Value |
|---|---|
| monday | 0 |
| tuesday | 1 |
| wednesday | 2 |
| thursday | 3 |
| friday | 4 |
| saturday | 5 |
| sunday | 6 |

## searchableEmbedType

| Name | Value |
|---|---|
| article | `article` |
| gifv | `gif` |
| image | `image` |
| sound | `sound` |
| video | `video` |

## skuIneligibilityReason

| Name | Value |
|---|---|
| other | 0 |
| ownsSkuOrBundleComponent | 1 |
| platformRestriction | 2 |

## snowflakeSelectDefaultValueType

| Name | Value |
|---|---|
| channel | `channel` |
| role | `role` |
| user | `user` |

## sortingMode

| Name | Value |
|---|---|
| relevance | `relevance` |
| timestamp | `timestamp` |

## sortingOrder

| Name | Value |
|---|---|
| asc | `asc` |
| desc | `desc` |

## stageInstancesPrivacyLevel

| Name | Value |
|---|---|
| public | 1 |
| guildOnly | 2 |

## status

| Name | Value |
|---|---|
| dnd | `dnd` |
| idle | `idle` |
| invisible | `invisible` |
| online | `online` |

## stickerFormatType

| Name | Value |
|---|---|
| png | 1 |
| apng | 2 |
| lottie | 3 |
| gif | 4 |

## stickerType

| Name | Value |
|---|---|
| standard | 1 |
| guild | 2 |

## subscriptionResponseStatusType

| Name | Value |
|---|---|
| active | 0 |
| inactive | 1 |
| ending | 2 |

## targetUsersJobStatusType

| Name | Value |
|---|---|
| unspecified | 0 |
| processing | 1 |
| completed | 2 |
| failed | 3 |

## teamMemberRole

| Name | Value |
|---|---|
| admin | `admin` |
| developer | `developer` |
| readOnly | `read_only` |

## teamMembershipState

| Name | Value |
|---|---|
| invited | 1 |
| accepted | 2 |

## textInputStyleType

| Name | Value |
|---|---|
| short | 1 |
| paragraph | 2 |

## threadAutoArchiveDuration

| Name | Value |
|---|---|
| oneHour | 60 |
| oneDay | 1440 |
| threeDay | 4320 |
| sevenDay | 10080 |

## threadSearchTagSetting

| Name | Value |
|---|---|
| matchAll | `match_all` |
| matchSome | `match_some` |

## threadSortOrder

| Name | Value |
|---|---|
| latestActivity | 0 |
| creationDate | 1 |

## threadSortingMode

| Name | Value |
|---|---|
| archiveTime | `archive_time` |
| creationTime | `creation_time` |
| lastMessageTime | `last_message_time` |
| relevance | `relevance` |

## timestampStyle

| Name | Value |
|---|---|
| longDate | `D` |
| longDateTime | `F` |
| relativeTime | `R` |
| longTime | `T` |
| shortDate | `d` |
| shortDateTime | `f` |
| shortTime | `t` |

## userNotificationSetting

| Name | Value |
|---|---|
| allMessages | 0 |
| onlyMentions | 1 |

## verificationLevel

| Name | Value |
|---|---|
| none | 0 |
| low | 1 |
| medium | 2 |
| high | 3 |
| veryHigh | 4 |

## videoQualityMode

| Name | Value |
|---|---|
| auto | 1 |
| full | 2 |

## webhookType

| Name | Value |
|---|---|
| guildIncoming | 1 |
| channelFollower | 2 |
| applicationIncoming | 3 |

## widgetImageStyle

| Name | Value |
|---|---|
| banner1 | `banner1` |
| banner2 | `banner2` |
| banner3 | `banner3` |
| banner4 | `banner4` |
| shield | `shield` |

## widgetUserDiscriminator

| Name | Value |
|---|---|
| zeroes | `0000` |
