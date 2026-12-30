import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  // The passkeys plugin shows its sheet over the app delegate's window, which only an app without
  // scenes has by itself. It is taken back with the scene: Flutter would move it to the next one.
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    (UIApplication.shared.delegate as? FlutterAppDelegate)?.window = window
  }

  override func sceneDidDisconnect(_ scene: UIScene) {
    super.sceneDidDisconnect(scene)
    (UIApplication.shared.delegate as? FlutterAppDelegate)?.window = nil
  }
}
