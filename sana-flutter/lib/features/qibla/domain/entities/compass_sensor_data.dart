class CompassSensorData {
  const CompassSensorData({
    required this.heading,
    required this.tilt,
    this.isLowAccuracy = false,
  });

  final double heading;
  final double tilt;
  final bool isLowAccuracy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompassSensorData &&
          heading == other.heading &&
          tilt == other.tilt &&
          isLowAccuracy == other.isLowAccuracy;

  @override
  int get hashCode => Object.hash(heading, tilt, isLowAccuracy);
}
