import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    
    var onScan: (UIImage) -> Void
    
    var body: some View {
        VStack {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                
                Button("Scan Receipt") {
                    onScan(image)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .padding()
            } else {
                VStack(spacing: 20) {
                    Text("Scan Receipt")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .padding(.bottom, 10)
                    
                    Text("Take a photo of your receipt or choose one from your library")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 20)
                    
                    Button(action: {
                        showImagePicker = true
                    }) {
                        Label("Open Camera", systemImage: "camera.fill")
                            .font(.title2)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
        }
        .fullScreenCover(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
                .ignoresSafeArea()
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.modalPresentationStyle = .fullScreen
        
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            picker.sourceType = .camera
            picker.cameraCaptureMode = .photo
            picker.allowsEditing = false
            // Hide native controls to remove the conflicting cancel button
            picker.showsCameraControls = false
            
            // Create a fully custom overlay
            let overlay = PassThroughView(frame: UIScreen.main.bounds)
            overlay.backgroundColor = .clear
            
            // --- Bottom Controls Area ---
            let bottomControls = UIView()
            bottomControls.translatesAutoresizingMaskIntoConstraints = false
            overlay.addSubview(bottomControls)
            
            NSLayoutConstraint.activate([
                bottomControls.leadingAnchor.constraint(equalTo: overlay.leadingAnchor),
                bottomControls.trailingAnchor.constraint(equalTo: overlay.trailingAnchor),
                bottomControls.bottomAnchor.constraint(equalTo: overlay.bottomAnchor),
                bottomControls.heightAnchor.constraint(equalToConstant: 150) // ample space for bottom controls
            ])
            
            // Shutter Button (Center)
            let shutterButton = UIButton(type: .custom)
            shutterButton.backgroundColor = .white
            shutterButton.layer.cornerRadius = 35
            shutterButton.layer.borderWidth = 4
            shutterButton.layer.borderColor = UIColor.gray.cgColor
            shutterButton.translatesAutoresizingMaskIntoConstraints = false
            
            bottomControls.addSubview(shutterButton)
            
            NSLayoutConstraint.activate([
                shutterButton.centerXAnchor.constraint(equalTo: bottomControls.centerXAnchor),
                shutterButton.centerYAnchor.constraint(equalTo: bottomControls.centerYAnchor, constant: -20),
                shutterButton.widthAnchor.constraint(equalToConstant: 70),
                shutterButton.heightAnchor.constraint(equalToConstant: 70)
            ])
            
            shutterButton.addTarget(context.coordinator, action: #selector(Coordinator.takePicture), for: .touchUpInside)
            
            // Gallery Button (Bottom Left)
            let galleryButton = UIButton(type: .system)
            galleryButton.setImage(UIImage(systemName: "photo.on.rectangle"), for: .normal)
            galleryButton.tintColor = .white
            galleryButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            galleryButton.layer.cornerRadius = 25 // Circular
            galleryButton.translatesAutoresizingMaskIntoConstraints = false
            
            bottomControls.addSubview(galleryButton)
            
            NSLayoutConstraint.activate([
                galleryButton.leadingAnchor.constraint(equalTo: bottomControls.leadingAnchor, constant: 30),
                galleryButton.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor),
                galleryButton.widthAnchor.constraint(equalToConstant: 50),
                galleryButton.heightAnchor.constraint(equalToConstant: 50)
            ])
            
            galleryButton.addTarget(context.coordinator, action: #selector(Coordinator.openGallery), for: .touchUpInside)
            
            // Switch Camera Button (Bottom Right)
            let switchButton = UIButton(type: .system)
            switchButton.setImage(UIImage(systemName: "arrow.triangle.2.circlepath"), for: .normal)
            switchButton.tintColor = .white
            switchButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            switchButton.layer.cornerRadius = 25 // Circular
            switchButton.translatesAutoresizingMaskIntoConstraints = false
            
            bottomControls.addSubview(switchButton)
            
            NSLayoutConstraint.activate([
                switchButton.trailingAnchor.constraint(equalTo: bottomControls.trailingAnchor, constant: -30),
                switchButton.centerYAnchor.constraint(equalTo: shutterButton.centerYAnchor),
                switchButton.widthAnchor.constraint(equalToConstant: 50),
                switchButton.heightAnchor.constraint(equalToConstant: 50)
            ])
            
            switchButton.addTarget(context.coordinator, action: #selector(Coordinator.switchCamera), for: .touchUpInside)
            
            // --- Top Controls Area ---
            
            // Close Button (Top Left)
            let closeButton = UIButton(type: .system)
            closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
            closeButton.tintColor = .white
            closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            closeButton.layer.cornerRadius = 20 // Circular
            closeButton.translatesAutoresizingMaskIntoConstraints = false
            
            overlay.addSubview(closeButton)
            
            NSLayoutConstraint.activate([
                closeButton.leadingAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.leadingAnchor, constant: 20),
                closeButton.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor, constant: 20),
                closeButton.widthAnchor.constraint(equalToConstant: 40),
                closeButton.heightAnchor.constraint(equalToConstant: 40)
            ])
            
            closeButton.addTarget(context.coordinator, action: #selector(Coordinator.closeCamera), for: .touchUpInside)
            
            // Flash Button (Top Right)
            let flashButton = UIButton(type: .system)
            flashButton.setImage(UIImage(systemName: "bolt.fill"), for: .normal) // Default to auto/off state visually
            flashButton.tintColor = .white
            flashButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            flashButton.layer.cornerRadius = 20 // Circular
            flashButton.translatesAutoresizingMaskIntoConstraints = false
            
            overlay.addSubview(flashButton)
            
            NSLayoutConstraint.activate([
                flashButton.trailingAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.trailingAnchor, constant: -20),
                flashButton.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor, constant: 20),
                flashButton.widthAnchor.constraint(equalToConstant: 40),
                flashButton.heightAnchor.constraint(equalToConstant: 40)
            ])
             
            flashButton.addTarget(context.coordinator, action: #selector(Coordinator.toggleFlash(_:)), for: .touchUpInside)
            
            picker.cameraOverlayView = overlay
        } else {
            picker.sourceType = .photoLibrary
        }
        
        context.coordinator.picker = picker
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        weak var picker: UIImagePickerController?
        var flashMode: UIImagePickerController.CameraFlashMode = .auto

        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        @objc func takePicture() {
            picker?.takePicture()
        }
        
        @objc func openGallery() {
            picker?.sourceType = .photoLibrary
        }
        
        @objc func closeCamera() {
            picker?.dismiss(animated: true)
        }
        
        @objc func switchCamera() {
            guard let picker = picker else { return }
            if picker.cameraDevice == .rear {
                picker.cameraDevice = .front
            } else {
                picker.cameraDevice = .rear
            }
        }
        
        @objc func toggleFlash(_ sender: UIButton) {
            guard let picker = picker else { return }
            
            if flashMode == .auto {
                flashMode = .on
                sender.setImage(UIImage(systemName: "bolt.fill"), for: .normal)
                sender.tintColor = .yellow
            } else if flashMode == .on {
                flashMode = .off
                sender.setImage(UIImage(systemName: "bolt.slash.fill"), for: .normal)
                sender.tintColor = .white
            } else {
                flashMode = .auto
                sender.setImage(UIImage(systemName: "bolt.badge.a.fill"), for: .normal)
                sender.tintColor = .white
            }
            picker.cameraFlashMode = flashMode
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            picker.dismiss(animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

// Custom view that allows touches to pass through to the underlying view (camera controls)
// unless the touch is on a subview (our gallery button)
class PassThroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let view = super.hitTest(point, with: event)
        return view == self ? nil : view
    }
}
