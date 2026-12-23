abstract final class MapCameraSettings {
  static const initialZoom = 17.0;
  static const locationZoom = 17.5;
  static const detailZoom = 18.4;
  static const followingZoom = 18.2;
  static const detailPitch = 60.0;
  static const overviewPitch = 40.0;

  static double pitch({required bool is3D, required bool overview}) => !is3D
      ? 0
      : overview
      ? overviewPitch
      : detailPitch;
}
