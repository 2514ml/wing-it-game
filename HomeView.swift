import SwiftUI
import SpriteKit

struct HomeView: View {
    private var scene: SKScene {
        let scene = WingItScene(size: CGSize(width: 390, height: 844))
        scene.scaleMode = .resizeFill
        return scene
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.20, green: 0.65, blue: 0.95),
                                    Color(red: 0.55, green: 0.82, blue: 0.98)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            SpriteView(scene: scene)
                .ignoresSafeArea()
        }
    }
}
