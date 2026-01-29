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
    let onTap: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Time indicator
            VStack(alignment: .trailing, spacing: 2) {
                Text(item.startTime, formatter: timeFormatter)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                
                if item.dirtyFlag {
                    Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }
            .frame(width: 60, alignment: .trailing)
            
            // Timeline indicator
            VStack(spacing: 4) {
                Circle()
                    .fill(timelineColor)
                    .frame(width: 10, height: 10)
                Rectangle()
                    .fill(timelineColor.opacity(0.3))
                    .frame(width: 2)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                
                if !item.description.isEmpty {
                    Text(item.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                if let lat = item.locationLat, let lng = item.locationLng {
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .font(.caption)
                        Text(String(format: "%.4f, %.4f", lat, lng))
                            .font(.caption)
                    }
                    .foregroundStyle(.tertiary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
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
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            Button {
                onEdit()
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
        }
    }
    
    private var timelineColor: Color {
        .accentColor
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
