import SwiftUI
import PhotosUI
import SwiftData

struct PhotoLogView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @State private var showCamera = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var previewImage: UIImage?
    @State private var showPreview = false

    var latestPhotoLog: DailyLog? {
        logs.first { $0.notes.contains("photo_taken") }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
                    if let latest = latestPhotoLog, let img = loadPhoto(for: latest) {
                        GeometryReader { geo in
                            ZStack(alignment: .center) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: geo.size.width, height: geo.size.height * 0.6)
                                    .clipped()
                                    .opacity(0.3)

                                if let current = previewImage {
                                    Image(uiImage: current)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: geo.size.width, height: geo.size.height * 0.6)
                                        .clipped()
                                        .opacity(0.9)
                                }
                            }
                        }
                        .frame(height: UIScreen.main.bounds.height * 0.5)
                    } else {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: UIScreen.main.bounds.height * 0.5)
                            .overlay(
                                Text("No reference photo yet.\nTake your first baseline.")
                                    .foregroundStyle(.gray)
                                    .multilineTextAlignment(.center)
                            )
                            .padding(.horizontal)
                    }

                    Spacer()

                    PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                        Label("Select from Library", systemImage: "photo.on.rectangle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)

                    Button {
                        showCamera = true
                    } label: {
                        Label("Take Photo (Camera)", systemImage: "camera.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)

                    Button {
                        if previewImage != nil {
                            savePhoto()
                        }
                    } label: {
                        Label("Save & Log", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(previewImage != nil ? Color.orange : Color.gray)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(previewImage == nil)
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Photo Log")
            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        previewImage = uiImage
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraView(image: $previewImage)
            }
        }
    }

    private func loadPhoto(for log: DailyLog) -> UIImage? {
        let url = getDocumentsDirectory().appendingPathComponent("photo_\(log.date.timeIntervalSince1970).jpg")
        return UIImage(contentsOfFile: url.path)
    }

    private func savePhoto() {
        guard let image = previewImage,
              let data = image.jpegData(compressionQuality: 0.8) else { return }

        let url = getDocumentsDirectory().appendingPathComponent("photo_\(Date().timeIntervalSince1970).jpg")
        try? data.write(to: url)

        let log = DailyLog(
            date: Date(),
            rating: 0,
            notes: "photo_taken",
            weight: 0,
            habitsCompleted: []
        )
        context.insert(log)
        previewImage = nil
    }

    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraView
        init(_ parent: CameraView) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
