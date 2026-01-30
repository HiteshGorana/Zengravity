//
//  ItineraryItemRow.swift
//  Zengravity
//
//  Reusable row component for itinerary items.
//

import SwiftUI

/// A reusable row component for displaying an itinerary item.
///
/// Designed for snapshot testing with Light/Dark mode and Dynamic Type.
struct ItineraryItemRow: View {
    let item: ItineraryItem
    let isLast: Bool
    let onTap: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    init(
        item: ItineraryItem,
        isLast: Bool = false,
        onTap: @escaping () -> Void,
        onEdit: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.item = item
        self.isLast = isLast
        self.onTap = onTap
        self.onEdit = onEdit
        self.onDelete = onDelete
    }
    
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Time indicator
            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                Text(item.startTime, formatter: ZGFormatters.timeFormatter)
                    .font(ZGFont.caption)
                    .foregroundStyle(Color.zgTextSecondary)
                
                if item.dirtyFlag {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.caption2)
                        .foregroundStyle(Color.zgSecondary)
                }
            }
            .frame(width: 50, alignment: .trailing)
            .padding(.top, Spacing.xxs)
            
            // Timeline indicator - extends full height of content
            TimelineIndicator(isLast: isLast)
                .padding(.top, Spacing.xs)
            
            // Content Card
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(item.title)
                    .font(ZGFont.headline)
                    .foregroundStyle(Color.zgTextPrimary)
                
                if !item.description.isEmpty {
                    Text(item.description)
                        .font(ZGFont.body)
                        .foregroundStyle(Color.zgTextSecondary)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                if let lat = item.locationLat, let lng = item.locationLng {
                    HStack(spacing: Spacing.xxs) {
                        Image(systemName: "location.fill")
                            .font(.caption2)
                        Text(String(format: "%.4f, %.4f", lat, lng))
                            .font(ZGFont.caption)
                    }
                    .foregroundStyle(Color.zgTextTertiary)
                    .padding(.top, Spacing.xxs)
                }
            }
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: CornerRadius.md)
        }
        .padding(.vertical, Spacing.xxs)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .contextMenu {
            Button {
                onEdit()
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
    
    private var timelineColor: Color {
        Color.zgAccent
    }
}

// MARK: - Timeline Indicator

/// A timeline indicator that shows a dot and connecting line.
/// The line extends to fill available height and is hidden for the last item.
private struct TimelineIndicator: View {
    let isLast: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Dot
            Circle()
                .fill(Color.zgAccent)
                .frame(width: 10, height: 10)
            
            // Connecting line - hidden for last item
            if !isLast {
                Rectangle()
                    .fill(Color.zgAccent.opacity(0.3))
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
            }
        }
    }
}

// MARK: - Preview

#Preview("Light Mode") {
    List {
        ItineraryItemRow(
            item: ItineraryItem(
                tripId: UUID(),
                startTime: Date(),
                title: "Arrive at Narita Airport",
                description: "Flight JL7, Terminal 2. Remember to pick up pocket WiFi.",
                locationLat: 35.7647,
                locationLng: 140.3863
            ),
            onTap: {},
            onEdit: {},
            onDelete: {}
        )
        
        ItineraryItemRow(
            item: ItineraryItem(
                tripId: UUID(),
                startTime: Date().addingTimeInterval(3600),
                title: "Take Narita Express to Shinjuku",
                description: ""
            ),
            onTap: {},
            onEdit: {},
            onDelete: {}
        )
    }
    .listStyle(.inset)
}

#Preview("Dark Mode") {
    List {
        ItineraryItemRow(
            item: ItineraryItem(
                tripId: UUID(),
                startTime: Date(),
                title: "Check in at Hotel",
                description: "Park Hyatt Tokyo, 52nd floor"
            ),
            onTap: {},
            onEdit: {},
            onDelete: {}
        )
    }
    .listStyle(.inset)
    .preferredColorScheme(.dark)
}

#Preview("Dynamic Type - Large") {
    List {
        ItineraryItemRow(
            item: ItineraryItem(
                tripId: UUID(),
                startTime: Date(),
                title: "Dinner at Sushi Dai",
                description: "Early arrival recommended, long queue expected"
            ),
            onTap: {},
            onEdit: {},
            onDelete: {}
        )
    }
    .listStyle(.inset)
    .environment(\.dynamicTypeSize, .accessibility1)
}
