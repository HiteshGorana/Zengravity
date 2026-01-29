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
        HStack(alignment: .top, spacing: 16) {
            // Time indicator
            VStack(alignment: .trailing, spacing: 2) {
                Text(item.startTime, formatter: timeFormatter)
                    .font(ZGFont.caption)
                    .foregroundStyle(Color.zgTextSecondary)
                
                if item.dirtyFlag {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.caption2)
                        .foregroundStyle(Color.zgSecondary)
                }
            }
            .frame(width: 50, alignment: .trailing)
            .padding(.top, 4)
            
            // Timeline indicator
            VStack(spacing: 0) {
                Circle()
                    .fill(Color.zgAccent)
                    .frame(width: 8, height: 8)
                
                // Continuous line
                Rectangle()
                    .fill(Color.zgAccent.opacity(0.2))
                    .frame(width: 2)
            }
            .padding(.top, 6)
            
            // Content Card
            VStack(alignment: .leading, spacing: 8) {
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
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .font(.caption2)
                        Text(String(format: "%.4f, %.4f", lat, lng))
                            .font(ZGFont.caption)
                    }
                    .foregroundStyle(Color.zgTextTertiary)
                    .padding(.top, 4)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 12)
        }
        .padding(.vertical, 0) // Remove default vertical padding to let line connect better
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
            .tint(Color.zgAccent)
        }
    }
    
    private var timelineColor: Color {
        Color.zgAccent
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
