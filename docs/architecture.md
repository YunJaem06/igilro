# 이길로 Flutter 아키텍처

## 현재 범위

Phase 1은 앱 기반을 구성했고, Phase 2에서 지도와 현재 위치 기능을 추가했다. Phase 3에서는 출발지·도착지의 지도 선택과 핀 표시, 선택 좌표로 기본 도보 경로를 검색하는 API 흐름과 경로선·전체 경로 카메라 조정을 연결했다. 장소명 검색은 이후 작업이다. 기능의 역할이 생기기 전에는 빈 Repository, UseCase, Notifier를 만들지 않는다.

## 현재 파일과 책임

| 위치 | 책임 |
| --- | --- |
| `lib/main.dart` | bootstrap 호출 |
| `app/bootstrap.dart` | Flutter 초기화, 환경 설정 검증, ProviderScope 구성 |
| `app/app.dart` | MaterialApp.router, 한국어 Material 지원, 테마 적용 |
| `app/di/app_providers.dart` | 환경 설정, Dio와 DioClient 생성 및 수명 관리 |
| `app/router/` | 이름을 가진 경로, GoRouter 생성·해제, 오류 경로 복구 |
| `app/theme/app_theme.dart` | 공통 Material 3 밝은 테마와 어두운 테마 |
| `app/pages/home_page.dart` | 지도/위치/경로 입력 View 조립, 위치 성공과 지도 터치를 선택 상태로 연결, Domain 좌표를 지도 렌더링 값으로 변환 |
| `app/guidance/` | 일반·예측 경로의 활성 결과 Provider와 길안내 지점의 지도 표현 조립 |
| `app/di/location_dependencies.dart` | 위치 Repository 구현체, 플랫폼 DataSource와 Mapper 조립 |
| `app/di/route_dependencies.dart` | 경로 검색 Repository 구현체, HTTP DataSource와 Mapper 조립 |
| `app/di/route_prediction_dependencies.dart` | 기존 경로와 독립적인 공공 3D 모델 예측 Repository·DataSource·Mapper 조립 |
| `core/config/app_config.dart` | 개발·스테이징·운영 환경과 API 서버 origin 검증 |
| `core/network/dio_client.dart` | JSON 통신 설정, GET/POST, 요청 취소, 통신 예외 변환 |
| `core/network/api_error_dto.dart` | 공통 서버 오류 JSON의 code/requestId 역직렬화 |
| `core/network/network_error_mapper.dart` | HTTP 상태와 Dio 오류를 기술에 독립적인 Failure로 변환 |
| `core/network/api_exception.dart` | DataSource에서 다루는 통신 경계 예외 |
| `core/error/failure.dart` | 불변 오류 값; Dio·Flutter에 의존하지 않음 |
| `core/error/result.dart` | Repository/UseCase의 성공·실패 반환 계약 |
| `core/geo/geo_coordinate.dart` | SDK·플랫폼에 독립적인 공통 좌표 값 |
| `features/map/presentation/state/map_state.dart` | 지도 로딩 상태, 카메라 목표, 현재 위치, 재생성 세션의 불변 값 |
| `features/map/presentation/providers/map_notifier.dart` | 준비/실패/재시도/현재 위치로 이동하는 동기 상태 동작 |
| `features/map/presentation/adapters/mapbox_controller.dart` | SDK 좌표 변환, 명령 순서 보장, 카메라·마커·경로선 제어 |
| `features/map/presentation/widgets/` | 네이티브 지도의 생성/해제, 로딩·실패 화면; 테스트 시 surface 교체 |
| `features/location/domain/` | 위치 값과 접근 계약, 서비스/권한/획득 순서, 오류에 맞는 설정 복구 |
| `features/location/data/` | 주입된 GeolocatorPlatform 호출, 위치 값 검증/변환, 예상 플랫폼 오류 변환 |
| `features/location/presentation/` | AsyncNotifier 상태, 위치 버튼·안내, 설정 복귀 시 재요청 |
| `features/route_search/domain/entities/` | 출발·도착 좌표와 선택 출처, 경로 요청·결과, 경로 형상·스냅·환경 평가 값 |
| `features/route_search/domain/usecases/search_route_use_case.dart` | 확정 좌표 검증과 UTC 요청 구성, Repository 호출·취소 |
| `features/route_search/data/` | 경로 HTTP 요청, DTO 역직렬화와 검증·Domain 변환, 요청 취소·오류 변환 |
| `features/route_search/presentation/state/` | 확정된 두 지점과 선택 중인 대상/후보를 구분하는 불변 상태 |
| `features/route_search/presentation/providers/route_selection_notifier.dart` | 선택 시작·미리보기·확정·취소·현재 위치 사용·교환·삭제 |
| `features/route_search/presentation/providers/route_search_notifier.dart` | 명시적 검색, 로딩·성공·실패 상태, 입력 변경 시 취소와 늦은 응답 무시 |
| `features/route_search/presentation/widgets/route_selection_panel.dart` | 선택 입력과 안내, 지도 준비 상태에 따른 선택 확정/두 지점 보기 버튼 |
| `features/route_search/presentation/widgets/route_search_control.dart` | 검색·재시도 버튼, 시간·거리·스냅 위치·접근 거리와 출처 표시 |
| `features/route_search/domain/entities/model_route_prediction.dart` | 모델 예측 경로·비율·스냅·평가 시각·버전·품질·진단값; 기존 높이 기반 그늘과 별도 타입 |
| `features/route_search/data/dto/model_route_prediction_dto.dart` | 예측 API만의 요청/응답 DTO와 좌표·LineString·스냅·예측값 역직렬화 |
| `features/route_search/presentation/providers/route_prediction_notifier.dart` | 예측 검색, 입력·시각·모드·검색 종류 변경 시 취소와 늦은 응답 무시 |
| `features/route_search/presentation/widgets/route_prediction_control.dart` | 시각·빠른 길/그늘 우선 선택, 예측 비율·미검증·자료 한계·출처 표시 |
| `features/map/presentation/state/map_marker.dart` | 경로 Domain에 의존하지 않는 좌표와 마커 역할의 렌더링 입력 |
| `features/map/presentation/adapters/map_pin_image.dart` | 코드로 그린 출발/도착/선택 핀을 네이티브 annotation 이미지로 변환 |

`*.g.dart`, `*.freezed.dart`는 생성된 파일이며 직접 수정하지 않는다. build.yaml에서 Freezed의 출력 포맷을 활성화한다. 생성 결과와 pubspec.lock을 저장소에 포함한다.

## 기능을 추가할 때의 구조

```text
lib/
  app/                         # 앱 조립과 화면 진입
  core/                        # 공통 기술 코드, 비즈니스 규칙 없음
  features/
    map/
    location/
    place_search/
    navigation/
    route_search/
    route_result/
    route_preference/
      presentation/
        pages/
        widgets/
        providers/             # ViewModel과 기능 의존성 계약
        state/
      domain/
        entities/
        repositories/          # interface
        usecases/
      data/
        datasources/
        dto/
        mappers/
        repositories/          # 구현체
  shared/                      # 둘 이상의 기능이 실제로 공유하는 코드
```

이 구조는 확장 시의 규칙이다. 현재 사용하지 않는 디렉터리는 만들지 않는다. 지도는 SDK 제어를 presentation의 adapter/widget 수명에 묶고, 카메라·선택 같은 순수 상태는 Notifier로 관리한다. 단순 지도 표시만으로 Domain/Data 계층을 억지로 만들지 않는다.

## 의존성과 상태 흐름

```text
View -> Notifier/AsyncNotifier -> UseCase -> Repository interface
                                             ^
                               Repository implementation -> DataSource -> DioClient

서버 JSON -> DTO -> Mapper -> Domain Entity -> UseCase -> immutable state -> View
```

- Domain은 순수 Dart와 공통 오류 계약에만 의존한다. Flutter, Riverpod, Dio, Mapbox, DTO, DataSource를 import하지 않는다.
- Data는 Domain에 의존하고, Presentation은 Domain과 Riverpod에 의존한다. View는 Repository, DataSource, Dio를 직접 호출하지 않는다.
- `app/di`가 기능의 Repository interface에 Data 구현체를 조립한다. 기능 내부는 Domain 타입의 Provider 계약을 정의하고 앱에서 override한다. 기능이 `app/di`를 역참조하지 않는다.
- `core`는 `app`, `features`를 참조하지 않는다. `shared`는 실제 공유하는 순수 모델·UI에만 사용한다.
- 다른 기능의 Data/Notifier 직접 참조를 피한다. 공통 화면 조립은 app이 맡고, 필요한 기능 간 계약은 공개 Domain 타입으로 제한한다.
- 상태를 바꾸는 동작은 Notifier 메서드로 전달한다. 동기는 Notifier, 네트워크 작업은 AsyncNotifier를 사용한다.
- AsyncValue가 loading/error를 표현하면 State에 같은 isLoading/error를 중복 저장하지 않는다. 입력 상태와 검색 결과 상태는 역할에 따라 분리한다.
- UseCase는 경로 검색, 권한을 포함한 현재 위치 획득처럼 의미가 있는 동작 단위로 만든다.

## Riverpod 구성

Phase 1의 appConfigProvider는 bootstrap에서 반드시 override한다. dioProvider가 구성 값을 관찰하고 Dio를 생성하며, ProviderContainer 해제 시 연결을 닫는다. dioClientProvider는 이 Dio를 사용하는 오류 변환 경계다. appRouterProvider도 컨테이너 해제 시 GoRouter를 해제한다.

공통 객체는 앱 수명 동안 유지하므로 keepAlive를 사용한다. 이후 화면 Notifier는 기본 자동 해제를 우선 사용하고, 요청 취소·SDK controller 해제를 각 소유자의 수명에 연결한다. Provider 선언은 불변 의존성 정의이며, 실제 객체와 상태는 컨테이너별로 생성된다.

Phase 2의 locationRepositoryProvider는 bootstrap에서 Data 구현체로 override한다. GetCurrentLocationUseCase가 서비스 → 권한 확인 → 필요 시 요청 → 위치 획득 순서를 소유한다. LocationNotifier는 초기화 시 권한을 요청하지 않고, 버튼 동작을 받아 AsyncValue<LocationFix?>를 갱신한다. AsyncValue가 로딩·오류를 표현하므로 별도 LocationState에 같은 필드를 중복하지 않는다. 진행 중 중복 동작을 막고 해제 후 도착한 응답은 무시한다.

MapNotifier는 SDK 객체를 갖지 않는다. MapboxSurface가 MapboxController를 소유하고 해제하며, 카메라 초기 viewport와 이후 이동 명령을 구분한다. 카메라 revision은 동일 좌표에 대한 재중앙 이동을 지원하고 session은 지도 재시도 시 네이티브 surface를 다시 만든다. 위치와 지도 feature는 서로 import하지 않는다. HomePage가 위치 성공을 MapNotifier 동작으로 연결한다. 지도 로직에 서버 Repository나 의미 없는 UseCase를 만들지 않는다.

RouteSelectionNotifier는 확정된 RouteEndpoints와 선택 중인 candidate를 분리한다. 지도 터치는 후보만 갱신하고 확인 동작이 해당 지점만 확정한다. 취소는 기존 위치를 보존한다. 현재 위치를 획득하는 동안 도착지를 선택해도 도착지 후보가 유지된다. RouteEndpoints가 완전성·동일 좌표 여부를 판단하며, 단순 값 편집을 위한 위임 UseCase는 만들지 않는다. 서버 검색은 별도의 UseCase/Repository/DataSource가 담당한다.

기본 경로 검색은 RouteSearchNotifier → SearchRouteUseCase → RouteRepository → RouteRepositoryImpl → RouteRemoteDataSource → DioClient로 실행한다. UseCase는 확정된 두 좌표의 존재·범위·동일 위치 여부를 확인하고 UTC 출발 시각의 RouteQuery를 구성한다. app/di/route_dependencies.dart가 구현체를 만들고 bootstrap이 기능의 Repository Provider 계약을 override한다. 기능은 app을 import하지 않는다.

RouteMapper는 요청에 walking/fastest와 정의된 필드만 포함하고, 성공 DTO를 경로·스냅·버전·출처·그늘 평가 Entity로 변환한다. GeoJSON의 경도/위도 순서와 필수 구조, 유한 좌표·거리, 정수 시간·개수, 비율 범위와 평가 시각을 검증한다. 선택 좌표는 RouteQuery에 유지하고 실제 경로 끝점과 접근 거리는 RouteSnapping에 별도로 보존한다. 미평가 지표의 null을 0으로 대체하지 않으며 버전 문자열을 해석하지 않는다. 응답의 미지 필드는 허용해 서버 확장을 수용한다.

RouteSearchNotifier는 명시적 버튼 동작에서만 검색한다. 확정 좌표를 관찰하여 변경 시 진행 중 요청과 결과를 정리하고 revision으로 늦은 응답을 무시한다. 지도 후보 미리보기는 확정 좌표를 바꾸지 않으므로 기존 결과를 보존한다. RouteSearchControl은 선택 중에도 구독을 유지하여 패널을 숨겼다는 이유로 결과를 잃지 않는다. 취소는 Domain Repository의 동작으로 노출하고 실제 CancelToken은 Data 계층에만 둔다.

HomePage는 경로 선택의 좌표·역할을 MapMarker로 변환해 MapCanvas에 전달한다. 지도 feature는 route_search를 import하지 않는다. 확정된 지점 변경은 MapNotifier.framePoints로 연결하며, 후보 위치 변경은 카메라를 이동시키지 않는다. MapboxController는 마커 갱신과 카메라 명령을 분리하고 실제 지도 크기에 맞는 padding으로 두 지점을 맞춘다. Mapbox 3의 TapInteraction.onMap을 네이티브 map 수명에 등록한다. SDK annotation/controller는 순수 상태에 저장하지 않는다.

검색 결과도 HomePage가 조립한다. 성공 결과의 path를 GeoCoordinate 목록인 MapCanvas.routePath로 전달하고 모든 경로 좌표와 입력 핀을 MapNotifier.framePoints에 전달한다. 경로 Domain 모델이나 API DTO를 지도 feature로 넘기지 않는다. 로딩·오류·입력 변경으로 결과가 사라지면 빈 경로를 전달해 이전 선을 제거한다. MapboxController는 전용 PolylineAnnotationManager를 위치·핀보다 먼저 만들고 서버의 스냅 지점 사이 형상만 그린다. 스타일 재로딩은 기존 manager를 제거하고 캐시를 초기화해 같은 경로·마커를 다시 적용한다. MapboxSurface는 프레임 안의 변경을 모아 레이아웃 이후 최신 지도 크기로 SDK 명령을 실행하고, 결과 패널이나 화면 크기 변경 시 전체 범위를 다시 맞춘다.

## 공공 3D 모델 예측 경계

`ModelRoutePredictionResponseDto` → `ModelRoutePredictionMapper` → `ModelRoutePrediction` 경로는 기존 `RouteSearchResponseDto`·`RouteCandidate`와 분리한다. modeledShadeRatio·baselineModeledShadeRatio·physicalShadeCoverage를 metrics.shadeRatio나 shadeEvaluation.AVAILABLE로 바꾸지 않는다. 요청은 mode를 명시하고 날짜를 지정하지 않으면 departureAt 자체를 생략한다. JSON 실수는 num.toDouble을 통해 정수 표기도 수용한다. 응답 버전은 불투명한 문자열로 저장하고 추가 JSON 필드는 허용한다.

RouteSearchKindNotifier가 일반 도보와 모델 예측을 구분한다. RouteComparisonNotifier는 확정 좌표·출발 시각·검색 종류를 관찰하고 변경 시 요청과 결과를 정리한다. CompareRoutePredictionsUseCase는 한 시각으로 fastest/shade를 순차 호출하고 평가 시각·그래프/장면/시간 모델·snapping·기준 시간이 같은지 검증한다. routingModelVersion은 모드별 탐색 알고리즘 식별자이므로 같을 필요가 없다. 카드 선택은 비교 결과를 재사용하고 통신하지 않는다. 실패를 일반 도보의 성공으로 대체하지 않는다. 지도에는 Domain/DTO 대신 선택 경로와 대안 경로의 좌표 목록을 전달한다.

PlaceSearchNotifier는 350ms debounce와 revision으로 이전 결과를 무시하며, PlaceRepositoryImpl은 Dio CancelToken을 소유한다. 검색 결과를 선택하면 RoutePoint에 이름·좌표·출처를 보존한다. 검색 공급자 인증 키는 서버 책임이다. 상단 입력과 하단 패널은 UI 조립을 맡고 경로 계산을 직접 수행하지 않는다.

원격 구현 통합 후 장소 검색은 domain/entities·repositories·usecases, data/dto·datasources·mappers·repositories, presentation/providers의 한 모델과 의존성을 공유한다. 이전 import 경로는 이 구현을 재공개한다. 전체 검색 페이지와 간단한 입력 시트 모두 같은 Provider를 사용하고 IME 조합이 끝난 뒤 검색한다. RoutePoint는 공급자 placeId와 출처를 보존하되 경로 요청에는 좌표만 전달한다. MapSearchSheet는 지도 자체의 높이를 바꾸고 네이티브 지도 idle 이후 카메라를 다시 맞춘다. 일반 도보의 RouteShadeInfo·RouteResultCard는 기존 높이 평가 모델만 사용하며 예측 구간 DTO와 혼합하지 않는다.

홈·결과·안내의 MapSearchSheet는 상태별 initialHeight를 사용해 기본 패널을 작게 표시하고, 화면 크기·글자 배율에 맞춰 제한한다. 사용자는 손잡이로 패널을 확장할 수 있다. RouteExplorerPanel의 비교 카드와 안내 시작은 기본 화면에 두고 미리보기·전체 안내·평가/접근/출처 정보는 상세 시트로 제공한다. GuidancePanel은 compact 안내/시간 카드를 사용하며 GuidanceDetailsSheet가 같은 Navigation Provider를 구독해 상세 정보를 갱신한다. 안내 판단과 시간 계산은 기존 Domain/Notifier에 유지한다.

NavigationNotifier는 WatchLocationUseCase로 권한 확인 후 전경 위치 스트림을 구독한다. 순수 Dart measureProgress는 경로 투영·남은 거리·방향·도착 조건을 계산한다. 부정확하거나 오래된 위치를 거르고 연속 이탈과 접근 중 상태를 구분한다. 이동하지 않아도 위치 갱신을 요청하고 마지막 유효 위치가 20초를 넘으면 weakGps로 전환하며 새로운 유효 위치로 복구한다. 일시 정지·종료·해제 시 스트림·위치 만료 타이머·미리보기 타이머를 취소한다. 안내 재개는 위치 구독과 카메라 추종을 함께 복구한다. HomePage는 앱 수명 주기의 정지를 연결하고 지도 카메라로 위치·방향을 전달한다. Mapbox SDK 객체는 지도 adapter에만 존재하며 비동기 초기화 단계 사이에 해제 여부를 확인한다.

PredictionCoverageNotifier는 별도 coverage 요청 수명을 소유하며 명시적 재시도로 복구한다. Repository의 coverage CancelToken은 경로 검색 토큰과 분리하여 두 요청이 서로 취소하지 않는다. Coverage DTO/Mapper는 bounds·center·보행망·출입 지점·연결성·출처를 순수 Domain으로 변환하고 bounds 순서·유한 좌표·정수 개수를 검증한다. HomePage는 초기 카메라와 ‘서울숲으로 이동’을 서버 bounds에 맞추고 MapCoverage로 바꾸어 지도에 전달한다. 범위 안의 연결 가능 여부를 클라이언트가 보장하지 않는다.

PredictedShadeSegment는 SHADE/SUNLIGHT·전체 꺾임 좌표·누적 거리와 구간 길이를 보존한다. Mapper는 유효한 LineString과 인접 구간의 좌표·거리 연속성, 반올림한 전체 거리와의 오차를 검증한다. HomePage는 이를 MapRouteSegment로 변환한다. MapRoutePaint의 전체 경로와 구간 상태·형상을 모두 비교하므로 경로 좌표가 같아도 시간 변경으로 달라진 구간을 다시 그린다. 이전 응답에 구간이 없으면 중립 선을 유지한다.

MapboxController는 GeoJSON source와 bounds fill/outline·보행망 layer를 관리하고, 대안 경로 → 선택 전체 경로 → 그늘 구간 → 스냅 끝점·현재 위치·선택 핀 순서로 annotation manager를 생성한다. 출입 지점의 SDK tap ID를 MapAccessPoint로 변환하며 앱에서 출발·도착을 확정한다. 스타일 재로딩은 모든 source·manager·렌더링 캐시를 다시 구성한다. DTO와 경로 Domain은 지도 feature로 전달하지 않는다.

3D 조명은 SolarPosition을 순수 MapLighting 값으로 변환하고 MapboxController에서 basemap preset과 ambient/directional light에 적용한다. 검색 전에는 선택한 출발 시각, 성공 후에는 evaluatedAt을 기준으로 삼는다. 시각을 지정하지 않은 지도는 MapboxSurface가 전경에서 1분마다, 앱 복귀 시 조명만 갱신하며 카메라를 이동시키지 않는다. 스타일 재로딩은 조명 캐시도 초기화한다. MapCameraSettings가 근접 화면 60도·전체 범위 40도·2D 0도와 확대 수준을 공유한다.

Mapbox 건물과 서버 공공 3D 자료는 다르다. 경로 색상은 서버 shadeSegments만 사용하며 전체 비율에서 구간·접근선·그림자 polygon을 만들지 않는다. 선택·대안·구간 경로선은 lineEmissiveStrength를 적용해 낮과 밤 모두 색을 읽을 수 있게 한다. 기존 위치 안내에는 색상 구간으로 쪼갠 선이 아닌 선택한 전체 경로를 전달한다.

실제 서버 확인은 `tool/verify_route_predictions.dart`에서 수행한다. 같은 좌표·시각으로 예측 fastest와 shade를 각각 호출하고 평가 시각·보행 그래프 버전·예측 장면 버전·snapping을 비교한다. 고정 수치 확인은 선택 사항이며 데이터 갱신 후에는 일반 동등성 확인만 실행할 수 있다. 2026-10-27에 캡처한 실제 전체 응답은 테스트 fixture이며 앱에서 응답을 고정 반환하는 코드가 아니다.

## 보행 길안내 데이터

일반 도보와 모델 예측의 nullable guidance는 공통 RouteGuidanceDto → RouteGuidanceMapper → RouteGuidance로 변환한다. DTO와 Entity는 route_search의 Data/Domain에 각각 두며, Mapper는 전체 경로의 geometryIndex·좌표·단계 순서·누적 거리·거리/시간 합을 확인한다. shadeSegments의 분할 인덱스를 안내 인덱스로 사용하거나 전체 geometry를 단순화하지 않는다. 누락된 과거 응답은 null, 미지원 status는 unknown, 미지원 maneuver는 방향 없는 unknown으로 유지한다. 횡단 신호등의 true/false/null도 보존한다.

navigation Domain은 route_search Domain의 불변 RouteGuidance만 참조하고, 반대 방향 의존성이나 Presentation/Data 간 직접 참조는 만들지 않는다. HomePage가 선택된 일반/예측 경로의 path·거리·시간·guidance를 NavigationRoute에 전달한다. measureProgress는 원본 segment index와 투영 비율을 보존하고 nextInstruction이 다음 서버 단계와 현재 위치에서의 거리를 계산한다. GuidanceState의 파생 instruction은 약한 GPS·일시 정지·접근 중·이탈 상태와 의심스러운 첫 이탈 위치에서 숨긴다. GuidancePanel은 Domain 값만 관찰하고 서버 instruction을 일반 Text로 표시한다. 신호 설치 정보와 실시간 신호 상태, 길안내 AVAILABLE과 그늘 품질은 별개다.

전체 목록과 지도 간 조립은 app/guidance의 activeRouteProvider를 기준으로 한다. 일반/모델 결과의 query·evaluatedAt·route id로 식별한 활성 경로를 공유한다. navigation의 guidanceSelectionProvider는 이 경로 식별자와 불변 RouteGuidance를 family 인자로 받아 수동 선택 index만 관리한다. GPS와 분리된 UI 상태이므로 별도 Repository/UseCase를 만들지 않는다. 오래 열린 목록의 콜백도 활성 경로 식별자가 일치할 때만 적용한다.

measureGuidanceSteps는 원본 geometry 진행 위치로 현재 구간의 시작 단계와 다음 단계를 계산한다. GuidanceState.stepProgress는 신뢰할 수 있는 위치에서만 이를 노출하고 도착 시에는 마지막 단계만 남긴다. 앱 조립 코드가 현재·다음·수동 선택의 중복 index를 합쳐 SDK에 독립적인 MapGuidancePoint로 변환한다. map feature는 navigation Presentation을 참조하지 않는다. MapboxController의 별도 원·라벨 manager가 이를 렌더링하며, 같은 입력의 재작성 방지·스타일 재로딩 복원·빈 목록 삭제를 처리한다. inspectCoordinate는 GPS currentLocation을 바꾸지 않고 카메라 목표와 추종 여부만 바꾼다.

## 안내 시간과 도착 완료

navigation/domain/navigation_timing.dart는 서버 구간별 durationToNextStep을 남은 구간 거리 비율로 보간하고, 원본 geometryIndex로 이미 지난 구간을 제외한다. 누적 구간 시간과 전체 duration의 반올림 차이는 비율로 보정한다. guidance가 없는 과거 응답은 전체 duration과 거리 진행률을 사용하며 0/음수 시간·유효하지 않은 진행 값으로 ETA를 만들지 않는다.

NavigationSession은 시작 시각·활성 구간 시작·누적 안내 시간·완료 시각을 가진 불변 값이다. 일시정지와 위치 오류는 활성 구간을 종료하고, 재개는 같은 세션을 이어간다. 도착 후에는 완료 시각과 안내 시간을 고정하고 늦은 위치 콜백을 무시한다. 새 경로 안내와 종료 시에는 세션을 초기화한다. 시각은 navigationNowProvider의 함수 의존성으로 주입해 테스트에서 시스템 시계나 실제 대기에 의존하지 않는다.

GuidanceState.hasReliableProgress는 안내문과 시간 추정이 공유하는 위치 신뢰 조건이다. timeEstimate는 신뢰할 수 있는 following 상태에서만 노출하며, 최근 위치 수신 시각과 남은 보행 시간으로 도착 시각을 만든다. 위치 없이 시간을 차감하는 타이머는 두지 않는다. GuidanceTimeCard는 현지 시각·날짜 경계를 표현하고 ArrivalSummaryCard는 실제 안내 세션과 가상 미리보기 결과를 구분한다. 현재 위치 추적·완료 처리·시간 표시를 위해 서버 API, DTO 또는 Native 코드는 추가하지 않는다.

## 오류 경계

```text
DioException -> DioClient -> ApiException(Failure)
                               |
                   Data Repository가 catch
                               v
                     Result.failure(Failure)
                               |
                   UseCase -> AsyncNotifier -> View
```

현재 DioClient는 HTTP 오류, 연결 오류, timeout, 취소, 인증서 오류, 깨진 JSON을 변환한다. 서버 code/requestId는 보존하고 서버 message는 화면 문구로 직접 사용하지 않는다. 오류 JSON이 없거나 잘못되어도 HTTP 상태 기반 처리가 동작한다.

이후 Repository는 ApiException과 DTO/Mapper의 데이터 오류를 공통 또는 기능별 Failure로 변환한다. 예상하지 못한 프로그래밍 오류까지 무조건 catch해서 숨기지 않는다. Notifier가 Result.failure를 AsyncValue.error로 바꾸고 Presentation에서 사용자 문구를 선택한다. 취소된 이전 요청은 사용자 오류로 표시하지 않는다. 자동 재시도는 실제 요청의 멱등성과 화면 동작을 검토한 뒤 정한다.

## 테스트

현재 Unit/Widget 테스트는 환경 설정, Dio 오류 경계, 위치 Mapper/Repository/UseCase, Notifier 중복 요청·해제·재시도, 권한 거부 복구, 지도 재생성, 좌표 순서, 화면·라우팅·큰 글꼴을 검증한다. 경로 입력은 선택 확정/취소, 교환/삭제, 동일 위치 검증, 비동기 현재 위치 획득 중 도착지 후보 보존, 지도 로드 실패/재시도와 마커 연결을 검증한다. 외부 서버 호출은 없다. integration_test/map_location_test.dart는 실제 Mapbox 스타일 로드, 위치 획득, SDK dispatch를 통한 네이티브 클릭 이벤트 처리, 도착지 선택·확정과 실제 카메라 영역의 두 좌표 포함을 검증한다. 물리적인 터치 입력과 권한 다이얼로그는 기기에서 별도로 확인한다.

기능별로 DTO/Mapper, Repository(Fake DataSource), UseCase(Fake Repository), Notifier(Provider override), Widget 테스트를 추가한다. Mapbox·위치 권한·실제 서버 연결은 기기 Integration Test로 확인한다. 서버의 공간 데이터 계산은 서버 테스트 책임이다.

CI는 잠금 파일 설치, 코드 재생성 및 생성 파일 일치, 포맷, analyze, 테스트, Android debug 빌드를 검사한다. iOS는 현재 로컬 Simulator 빌드로 확인하며 macOS CI는 기능 추가 시 확장한다.

## Native 경계

Android Kotlin은 Flutter 패키지로 해결되지 않는 플랫폼 기능이 있을 때 사용한다. MethodChannel의 호출·타입 변환은 플랫폼 DataSource에 두며, Presentation/Domain에 채널 이름과 플랫폼 타입을 노출하지 않는다.

## 참고

- [Flutter 앱 아키텍처](https://docs.flutter.dev/app-architecture/guide)
- [Riverpod 코드 생성](https://riverpod.dev/docs/concepts/about_code_generation)
- [Freezed](https://pub.dev/packages/freezed)
- [go_router 이름 기반 경로](https://pub.dev/documentation/go_router/latest/topics/Named%20routes-topic.html)
