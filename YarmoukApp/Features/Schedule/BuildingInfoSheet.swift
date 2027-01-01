import SwiftUI
import MapKit

// MARK: - Room & Building Quick Info Sheet w/ Apple & Google Maps Launch
struct BuildingInfoSheet: View {
    let roomTitle: String
    let building: CampusBuilding
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.md) {
                    // Compact Interactive Map Preview
                    Map(initialPosition: .region(MKCoordinateRegion(
                        center: CLLocationCoordinate2D(latitude: building.latitude, longitude: building.longitude),
                        span: MKCoordinateSpan(latitudeDelta: 0.004, longitudeDelta: 0.004)
                    ))) {
                        Marker(building.name, coordinate: CLLocationCoordinate2D(latitude: building.latitude, longitude: building.longitude))
                            .tint(YUTheme.Colors.primaryEmerald)
                    }
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous)
                            .strokeBorder(YUTheme.Colors.border, lineWidth: 1)
                    )

                    // Room & Building Details Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            YUStatusPill(text: building.code, icon: "building.2.fill", style: .emeraldSoft)
                            Spacer()
                            Text(roomTitle)
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        }

                        Text(building.name)
                            .font(YUTheme.Typography.titleLarge)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        Text(building.facultyName)
                            .font(YUTheme.Typography.subheadline)
                            .foregroundStyle(YUTheme.Colors.textSecondary)

                        Divider().overlay(YUTheme.Colors.separator)

                        HStack {
                            Label(building.floorInfo, systemImage: "stairs")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            Spacer()
                        }

                        // Facilities chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(building.facilities, id: \.self) { facility in
                                    Text(facility)
                                        .font(YUTheme.Typography.captionSmall)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(YUTheme.Colors.cardSecondary, in: Capsule())
                                }
                            }
                        }

                        HStack {
                            Text(YUStrings.Schedule.coordinatesLabel)
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                            Spacer()
                            Text(String(format: "%.4f° N, %.4f° E", building.latitude, building.longitude))
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                                .tabularNumbers()
                        }
                    }
                    .yuCard()

                    // Maps Deep Link CTAs
                    VStack(spacing: 10) {
                        Button {
                            YUHaptics.light()
                            DeepLinkHelper.openAppleMaps(latitude: building.latitude, longitude: building.longitude, label: building.name)
                        } label: {
                            HStack {
                                Image(systemName: "map.fill")
                                Text(YUStrings.Schedule.openAppleMaps)
                            }
                            .font(YUTheme.Typography.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(YUTheme.Gradients.emeraldCard, in: Capsule())
                        }
                        .buttonStyle(YUScaleButtonStyle())

                        Button {
                            YUHaptics.light()
                            DeepLinkHelper.openGoogleMaps(latitude: building.latitude, longitude: building.longitude, label: building.name)
                        } label: {
                            HStack {
                                Image(systemName: "location.north.line.fill")
                                Text(YUStrings.Schedule.openGoogleMaps)
                            }
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(YUTheme.Colors.emeraldSoft, in: Capsule())
                        }
                        .buttonStyle(YUScaleButtonStyle())
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Schedule.roomInfoTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}
