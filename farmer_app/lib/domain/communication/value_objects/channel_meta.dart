class ChannelRole {
  final String id;
  final String name;
  final List<ChannelPermission> permissions;

  ChannelRole({
    required this.id,
    required this.name,
    required this.permissions,
  });
}

enum ChannelPermission {
  readMessages,
  sendMessages,
  manageMessages,
  manageMembers,
  manageChannel,
  broadcastAnnouncement,
  startVoiceSpace,
  startLivestream,
}
