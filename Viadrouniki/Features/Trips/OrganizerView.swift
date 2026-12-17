import SwiftUI

struct OrganizerView: View {
    let name: String
    let initials: String

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Text(initials).font(.subheadline.weight(.semibold)).frame(
                width: 40,
                height: 40
            ).foregroundStyle(Color(.onAccentContainer)).background(
                Color(.accentContainer),
                in: Circle()
            ).accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "Организатор").font(.caption).foregroundStyle(.secondary)
                Text(verbatim: name).font(.body)
            }
        }
    }
}

#Preview("Light") {
    OrganizerView(name: "Дима Фил", initials: "ДФ").padding(Spacing.xl)
        .background(Color(.systemGroupedBackground))
}

#Preview("Dark") {
    OrganizerView(name: "Дима Фил", initials: "ДФ").padding(Spacing.xl)
        .background(Color(.systemGroupedBackground)).preferredColorScheme(.dark)
}
