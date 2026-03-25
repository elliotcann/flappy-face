import SwiftUI
import PhotosUI

struct StartScreenView: View {
    @ObservedObject var gameState: GameStateManager
    @State private var selectedItem: PhotosPickerItem?
    @State private var showingImagePicker = false

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.30, green: 0.75, blue: 0.93),
                    Color(red: 0.66, green: 0.90, blue: 0.96)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Ground at bottom
            VStack {
                Spacer()
                Rectangle()
                    .fill(Color(red: 0.3, green: 0.7, blue: 0.2))
                    .frame(height: 4)
                Rectangle()
                    .fill(Color(red: 0.85, green: 0.75, blue: 0.45))
                    .frame(height: 80)
            }
            .ignoresSafeArea(edges: .bottom)

            VStack(spacing: 24) {
                Spacer()
                    .frame(height: 40)

                // Title
                Text("FLAPPY")
                    .font(.system(size: 52, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 3, x: 2, y: 2)

                Text("FACE")
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
                    .shadow(color: .orange.opacity(0.5), radius: 3, x: 2, y: 2)
                    .offset(y: -15)

                // Face preview with bounce
                FacePreviewView(image: FaceManager.shared.faceImage, size: 140)
                    .padding(.top, 10)

                // Upload button
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Upload Your Face")
                            .fontWeight(.bold)
                    }
                    .font(.title3)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color.orange)
                            .shadow(color: .orange.opacity(0.4), radius: 5, y: 3)
                    )
                }
                .onChange(of: selectedItem) { _, newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                           let uiImage = UIImage(data: data) {
                            FaceManager.shared.setFace(uiImage)
                            gameState.faceImage = FaceManager.shared.faceImage
                        }
                    }
                }

                Spacer()

                // Play button
                Button(action: { gameState.startGame() }) {
                    Text("PLAY")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 65)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.green)
                                .shadow(color: .green.opacity(0.4), radius: 8, y: 4)
                        )
                }

                // High scores button
                Button(action: { gameState.showHighScores() }) {
                    HStack {
                        Image(systemName: "trophy.fill")
                        Text("High Scores")
                            .fontWeight(.semibold)
                    }
                    .font(.title3)
                    .foregroundColor(.yellow)
                }
                .padding(.bottom, 100)
            }
        }
    }
}
