# 3D 건물·시간대별 그림자 확인

2026-12-16 Windows / Samsung SM-A165N에서 실제 Mapbox 지도를 확인했다. 서버 API를 호출하거나 서버 코드·설정·프로세스를 변경하지 않고 지도 렌더링을 검증했다.

## 적용한 동작

- 출발 시각을 바꾸면 검색 성공 전에도 조명에 반영한다. 성공한 예측 결과는 서버 evaluatedAt을 사용한다.
- 현재 시각 지도는 전경에서 1분마다, 앱 복귀 시 조명을 갱신한다. 조명 갱신만으로 카메라를 이동시키지 않는다.
- 태양 고도·방위각으로 directional light를 설정하고 ambient 0.32 / sunlight 0.9 / shadow 0.9로 낮의 명암을 조정했다. 밤에는 태양 조명과 태양 그림자를 끄고 ambient 0.26을 유지한다. 태양 고도에 따라 day / dawn / dusk / night preset을 선택한다.
- 근접 화면 기울기는 60도, 전체 경로·검색 범위는 40도, 2D는 0도다. 초기 확대 17, 현재 위치 이동 17.5, 안내 지점 확인 18.4, 위치 추종 18.2를 사용한다. 전체 범위 맞춤은 실제 좌표와 지도 크기로 계산한다.
- 경로선은 emissive strength 1을 사용해 지도 조명과 무관하게 서버 구간 색상을 읽을 수 있게 한다.

## 실기기 확인

고정 관찰 지점 `(127.0415, 37.5478)`, 확대 18, 기울기 60도에서 `2026-10-28` 한국 시각으로 비교했다. 이 좌표는 지도 관찰용이며 서버 지원 범위나 경로 존재 여부를 뜻하지 않는다.

| 한국 시각 | 태양 고도 | 태양 방위각 | 확인 |
| --- | --- | --- | --- |
| 09:00 | 약 22.0도 | 약 127.5도 | 건물에서 북서쪽으로 드리워지는 그림자 |
| 12:00 | 약 39.6도 | 약 175.1도 | 오전·오후보다 높은 태양과 달라진 그림자 방향 |
| 15:00 | 약 26.6도 | 약 225.8도 | 오전 반대편으로 이동한 그림자 |
| 21:00 | 약 -40.1도 | 약 286.2도 | 태양 그림자 없이 어두운 조명 유지 |

네 장의 실제 네이티브 지도 PNG를 직접 확인했다. 자동 검사는 SDK에 적용된 태양 방향·cast-shadows, 전체 좌표의 카메라 포함, 40도/0도/60도 전환과 18.4 확대, 스타일 재로딩 후 야간 조명 복원을 확인했다. 네이티브 카메라 검사는 애니메이션이 끝날 때까지 기다린다.

전체 Unit/Widget 테스트 406개 통과, 기존 실서버 선택 테스트 2개 제외, 정적 분석과 238개 Dart 파일 포맷 검사를 통과했다. Android arm64 debug APK를 빌드하고 삼성 기기에 일반 앱으로 다시 설치했다. 홈 지도에서 건물·그림자, 입력·모드 버튼과 Mapbox 로고·출처 버튼이 함께 표시되는 것을 확인했다. iOS 실기기와 현장 그늘 정확도는 이 검사에 포함하지 않았다.

## 재현

공개 Mapbox 토큰을 로컬 설정에 준비하고 Android 기기를 연결한다. 서버나 위치 권한은 필요하지 않다.

```sh
flutter drive --driver=test_driver/map_lighting_driver.dart \
  --target=integration_test/map_lighting_test.dart --no-pub --debug \
  -d <device-id> --dart-define-from-file=config/development.local.json \
  --dart-define=IGILRO_LIGHTING_REPORT=after
```

실제 지도 스냅샷과 태양·카메라 측정값은 Git에서 제외한 `.dart_tool/map-lighting-after/`의 `hour-9.png`, `hour-12.png`, `hour-15.png`, `hour-21.png`, `report.json`에 저장된다. 테스트용 앱이 일반 앱을 대체하므로 검증 후 일반 `flutter run` 또는 APK 설치로 복구한다.

Mapbox 시각 그림자는 Mapbox 건물 자료를 사용한다. 서버 공공 3D 장면이나 실제 그림자와 일치한다고 보장하지 않는다. 경로의 초록·주황 구간은 계속 서버 shadeSegments만 사용한다. 이 작업은 공공 3D mesh나 서버 그림자 polygon을 앱에 추가하는 기능은 포함하지 않는다.

## 성능 확인 상태

앱 전반의 잔렉 제보에 대해 Android arm64 프로파일 APK 빌드를 완료했다. 로컬 산출물은 Git에서 제외한 `.dart_tool/performance/igilro-profile.apk`에 보관한다. 실기기를 연결할 수 없어 디버그·프로파일 모드의 프레임 시간 비교는 수행하지 않았다. 위 기능·시각 검증은 성능 검증을 대신하지 않으며, 잔렉의 원인과 개선 여부는 아직 확정하지 않았다.

다음 기기 확인에서는 아래 명령으로 프로파일 모드를 실행하고, 동일 조작의 프레임 시간과 Flutter 화면·Mapbox 지도의 렌더링 부하를 확인한다.

```sh
flutter run --profile -d <device-id> \
  --dart-define-from-file=config/development.local.json
```
