import SwiftUI
import MapKit

struct CampusMapView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedBuilding: CampusBuilding?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: 32.5382, longitude: 35.8538),
                    span: MKCoordinateSpan(latitudeDelta: 0.0085, longitudeDelta: 0.0085)
                ))) {
                    ForEach(appState.buildings) { b in
                        Marker(b.name, coordinate: CLLocationCoordinate2D(latitude: b.latitude, longitude: b.longitude))
                            .tint(YUTheme.Colors.primaryEmerald)
                    }
                }
                .frame(height: 290)
                .clipShape(RoundedRectangle(cornerRadius: YUTheme.Radii.hero, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: YUTheme.Radii.hero, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))

                ForEach(appState.buildings) { building in
                    Button {
                        YUHaptics.light()
                        selectedBuilding = building
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(YUTheme.Colors.emeraldSoft)
                                    .frame(width: 48, height: 48)
                                Text(building.code)
                                    .font(YUTheme.Typography.captionSmall)
                                    .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(building.name)
                                    .font(YUTheme.Typography.headline)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                Text(building.facultyName)
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "location.fill")
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        }
                        .yuCard(cornerRadius: 18, padding: 14)
                    }
                    .buttonStyle(YUScaleButtonStyle())
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Services.campusMap)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedBuilding) { b in
            BuildingInfoSheet(roomTitle: b.floorInfo, building: b)
                .presentationDetents([.medium, .large])
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
