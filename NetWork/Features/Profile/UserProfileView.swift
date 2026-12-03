//
//  userProfileView.swift
//  NetWork
//
//  Created by Rezka Yuspi on 3/25/25.
//

import SwiftUI
import FirebaseAuth

struct UserProfileView: View {
    @StateObject private var otherUserProfileViewModel: OtherUserProfileViewModel
    @StateObject private var userPostsViewModel: UserPostsViewModel
    
    @Environment(\.dismiss) private var dismiss

    @State private var lateRequestWarning: Bool = false
    @State private var pendingRequestPost: HitPost?

    init(userID: String) {
        _otherUserProfileViewModel = StateObject(wrappedValue: OtherUserProfileViewModel(userID: userID))
        _userPostsViewModel = StateObject(wrappedValue: UserPostsViewModel(userID: userID, autoFetch: false))
    }
    
    var body: some View {
        ScrollView {
            VStack {
                HeaderView(viewModel: otherUserProfileViewModel)
                InfoView(viewModel: otherUserProfileViewModel)
                BiographyView(viewModel: otherUserProfileViewModel)
                FriendButtonView(targetUserID: otherUserProfileViewModel.uid)
                
                if otherUserProfileViewModel.friendshipStatus == .friends {
                    Picker("Order", selection: $userPostsViewModel.active) {
                        Text("Active").tag(true)
                        Text("Past").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .onChange(of: userPostsViewModel.active) {
                          Task { try? await userPostsViewModel.fetchUserPosts() }
                    }

                    ForEach(userPostsViewModel.hits) { post in
                        PostPreviewCard(post: post,
                                        showConfirm: false,
                                        onConfirm: {},
                                        showJoinButton: post.userID != Auth.auth().currentUser?.uid,
                                        onJoinRequest: {
                                            if userPostsViewModel.isRequestingLate(for: post) {
                                                pendingRequestPost = post
                                                lateRequestWarning = true
                                            } else {
                                                userPostsViewModel.sendRequest(for: post)
                                            }
                                        },
                                        isRequested: userPostsViewModel.requestedPostIDs.contains(post.id),
                                        onCancelRequest: { userPostsViewModel.cancelRequest(for: post) },
                                        isAccepted: userPostsViewModel.acceptedPostIDs.contains(post.id)
                        )
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 2)
            .ignoresSafeArea(.container, edges: .horizontal)
            .task {
                if otherUserProfileViewModel.friendshipStatus == .friends {
                    try? await userPostsViewModel.fetchUserPosts()
                    userPostsViewModel.fetchExistingRequests()
                    userPostsViewModel.fetchAcceptedRequests()
                }
            }
            .onChange(of: otherUserProfileViewModel.friendshipStatus) { _, status in
                if status == .friends {
                    Task { try? await userPostsViewModel.fetchUserPosts() }
                    userPostsViewModel.fetchExistingRequests()
                    userPostsViewModel.fetchAcceptedRequests()
                }
            }
            .toolbar {
                ToolbarItem (placement: .navigationBarLeading) {
                    BackButton(padded: false)
                }
            }
            .navigationBarBackButtonHidden(true)
            .alert("Error", isPresented: Binding(
                get: { userPostsViewModel.errorMessage != nil },
                set: { if !$0 { userPostsViewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(userPostsViewModel.errorMessage ?? "")
            }
            .alert("Requesting Late", isPresented: $lateRequestWarning) {
                Button("Cancel", role: .cancel) {
                    pendingRequestPost = nil
                }
                Button("Request Anyway") {
                    if let post = pendingRequestPost {
                        userPostsViewModel.sendRequest(for: post)
                    }
                    pendingRequestPost = nil
                }
            } message: {
                Text(lateRequestMessage)
            }
        }
    }

    private var lateRequestMessage: String {
        guard let post = pendingRequestPost else {
            return "Request anyway?"
        }
        let minutesRemaining = userPostsViewModel.minutesUntilHit(for: post)
        return "This hit starts in \(minutesRemaining) minute\(minutesRemaining == 1 ? "" : "s"). The host may already have plans set, but they could still accept you."
    }
}

#Preview {
    UserProfileView(userID: "9qVSt63nrjaqiBm79ZNoOxM7AFd2")
}
