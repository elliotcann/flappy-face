import UIKit

class FacePickerViewController: UIViewController {

    private let imageView    = UIImageView()
    private let statusLabel  = UILabel()
    private let useButton    = UIButton(type: .system)
    private let cameraButton = UIButton(type: .system)
    private let libraryButton = UIButton(type: .system)
    private var croppedFace: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Change Face"
        view.backgroundColor = UIColor(red: 0.49, green: 0.78, blue: 0.97, alpha: 1)
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Cancel", style: .plain, target: self, action: #selector(cancel))
        setupUI()
    }

    private func setupUI() {
        // Preview circle
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 75
        imageView.layer.borderWidth = 4
        imageView.layer.borderColor = UIColor.white.cgColor
        imageView.backgroundColor = UIColor(white: 1, alpha: 0.3)
        if let saved = FaceManager.shared.savedFace() {
            imageView.image = saved
        }
        view.addSubview(imageView)

        // Status
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.text = "Choose a photo — your face will be\nauto-detected and cropped."
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.font = UIFont.systemFont(ofSize: 15)
        statusLabel.textColor = .white
        view.addSubview(statusLabel)

        // Buttons
        cameraButton.setTitle("Take Photo", for: .normal)
        cameraButton.addTarget(self, action: #selector(takePhoto), for: .touchUpInside)
        styleButton(cameraButton, color: UIColor(red: 0.2, green: 0.55, blue: 0.9, alpha: 1))

        libraryButton.setTitle("Choose from Library", for: .normal)
        libraryButton.addTarget(self, action: #selector(chooseLibrary), for: .touchUpInside)
        styleButton(libraryButton, color: UIColor(red: 0.2, green: 0.55, blue: 0.9, alpha: 1))

        useButton.setTitle("Use This Face", for: .normal)
        useButton.addTarget(self, action: #selector(useFace), for: .touchUpInside)
        styleButton(useButton, color: UIColor(red: 0.25, green: 0.75, blue: 0.2, alpha: 1))
        useButton.isHidden = true

        let stack = UIStackView(arrangedSubviews: [cameraButton, libraryButton, useButton])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            imageView.widthAnchor.constraint(equalToConstant: 150),
            imageView.heightAnchor.constraint(equalToConstant: 150),

            statusLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            stack.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 32),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }

    private func styleButton(_ button: UIButton, color: UIColor) {
        button.backgroundColor = color
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        button.layer.cornerRadius = 24
        button.heightAnchor.constraint(equalToConstant: 48).isActive = true
    }

    @objc private func takePhoto() {
        presentPicker(source: .camera)
    }

    @objc private func chooseLibrary() {
        presentPicker(source: .photoLibrary)
    }

    private func presentPicker(source: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(source) else {
            statusLabel.text = "This source is not available on this device."
            return
        }
        let picker = UIImagePickerController()
        picker.sourceType = source
        picker.delegate = self
        picker.allowsEditing = false
        present(picker, animated: true)
    }

    @objc private func useFace() {
        guard let face = croppedFace else { return }
        FaceManager.shared.saveFace(face)
        dismiss(animated: true) {
            NotificationCenter.default.post(name: .faceDidUpdate, object: nil)
        }
    }

    @objc private func cancel() {
        dismiss(animated: true)
    }
}

// MARK: - Image picker delegate
extension FacePickerViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController,
                                didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage else { return }

        statusLabel.text = "Detecting face…"
        FaceManager.shared.cropFace(from: image) { [weak self] cropped in
            guard let self = self else { return }
            if let cropped = cropped {
                self.croppedFace = cropped
                self.imageView.image = cropped
                self.useButton.isHidden = false
                self.statusLabel.text = "Looking good! Tap 'Use This Face'."
            } else {
                self.statusLabel.text = "Couldn't crop face. Try another photo."
            }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

extension Notification.Name {
    static let faceDidUpdate = Notification.Name("faceDidUpdate")
}
