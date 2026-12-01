class EventCapacity {
  final int? totalLimit;
  final int? registrationLimit;
  final bool waitlistEnabled;
  final int? waitlistLimit;

  const EventCapacity({
    this.totalLimit,
    this.registrationLimit,
    this.waitlistEnabled = false,
    this.waitlistLimit,
  });

  bool get isUnlimited => totalLimit == null;
}
