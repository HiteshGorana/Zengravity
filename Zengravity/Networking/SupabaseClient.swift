//
//  SupabaseClient.swift
//  Zengravity
//

import Foundation
import Supabase

/// Global access to the Supabase client.
/// 
/// Configure credentials via:
/// 1. Environment variables: SUPABASE_URL, SUPABASE_ANON_KEY
/// 2. Or create a Secrets.xcconfig file (gitignored)
enum SupabaseConfig {
    static var url: URL {
        guard let urlString = ProcessInfo.processInfo.environment["SUPABASE_URL"]
                ?? Bundle.main.infoDictionary?["SUPABASE_URL"] as? String,
              let url = URL(string: urlString) else {
            fatalError("Missing SUPABASE_URL. Set via environment variable or Info.plist.")
        }
        return url
    }
    
    static var anonKey: String {
        guard let key = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"]
                ?? Bundle.main.infoDictionary?["SUPABASE_ANON_KEY"] as? String else {
            fatalError("Missing SUPABASE_ANON_KEY. Set via environment variable or Info.plist.")
        }
        return key
    }
}

let supabase = SupabaseClient(
    supabaseURL: SupabaseConfig.url,
    supabaseKey: SupabaseConfig.anonKey,
    options: SupabaseClientOptions(
        auth: .init(
            emitLocalSessionAsInitialSession: true
        )
    )
)
