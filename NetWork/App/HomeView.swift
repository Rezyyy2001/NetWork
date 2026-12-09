//
//  homeView.swift
//  NetWork
//
//  Created by Rezka Yuspi on 10/26/24.
//

import SwiftUI

struct HomeView: View {
    let currentUserID: String

    var body: some View {
        TabView {
            HitsView()
                .tabItem { Label("Hits", systemImage: "figure.tennis") }
            ServiceView(currentUserID: currentUserID)
                .tabItem { Label("Service", systemImage: "globe") }
            PostView()
                .tabItem { Label("Post", systemImage: "plus.app") }
            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
            ProfileView(currentUserID: currentUserID)
                .tabItem { Label("Profile", systemImage: "person") }
        }
    }
}

#Preview {
    HomeView(currentUserID: "preview-user")
}

