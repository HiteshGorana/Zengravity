//
//  SupabaseClient.swift
//  Zengravity
//

import Foundation
import Supabase

/// Global access to the Supabase client.
enum SupabaseKey {
    static let url = URL(string: "https://kizibvlwnpdhrvavgzdo.supabase.co")!
    static let anonKey = "sb_publishable_iCKQgIQN3mJmF5Hes3Wcyg_4p3XBXvA"
}

let supabase = SupabaseClient(
    supabaseURL: SupabaseKey.url,
    supabaseKey: SupabaseKey.anonKey,
    options: SupabaseClientOptions(
        auth: .init(
            emitLocalSessionAsInitialSession: true
        )
    )
)


