import SwiftUI

// MARK: - Photos View
struct PhotosView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var showImagePicker = false
    @State private var selectedCategory: PhotoCategory = .before
    @State private var pickedImage: UIImage?
    @State private var showAddPhotoSheet = false
    @State private var photoToDelete: PhotoItem?
    @State private var showDeleteAlert = false
    @State private var captionText = ""
    @State private var roomName = ""

    private var photos: [PhotoItem] { appViewModel.photos(for: projectId) }
    private var filteredPhotos: [PhotoItem] { photos.filter { $0.category == selectedCategory } }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Category tabs
                HStack(spacing: 0) {
                    ForEach(PhotoCategory.allCases, id: \.self) { cat in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                selectedCategory = cat
                            }
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: cat.icon)
                                    .font(.system(size: 16, weight: selectedCategory == cat ? .semibold : .regular))
                                    .foregroundColor(selectedCategory == cat ? .appTerracotta : .appTextSecondary)
                                Text(cat.rawValue)
                                    .font(.system(size: 11, weight: selectedCategory == cat ? .semibold : .regular, design: .rounded))
                                    .foregroundColor(selectedCategory == cat ? .appTerracotta : .appTextSecondary)
                                Rectangle()
                                    .fill(selectedCategory == cat ? Color.appTerracotta : Color.clear)
                                    .frame(height: 2)
                                    .cornerRadius(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                    }
                }
                .background(Color.cardBackground)
                .shadow(color: Color.appText.opacity(0.05), radius: 4, x: 0, y: 2)

                if filteredPhotos.isEmpty {
                    Spacer()
                    EmptyStateView(
                        icon: "photo.on.rectangle.angled",
                        title: "No Photos",
                        message: "Add photos to document your \(selectedCategory.rawValue.lowercased()).",
                        buttonTitle: "Add Photo",
                        action: { showAddPhotoSheet = true }
                    )
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVGrid(
                            columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                            spacing: 4
                        ) {
                            ForEach(filteredPhotos) { photo in
                                PhotoThumbnail(photo: photo)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            photoToDelete = photo
                                            showDeleteAlert = true
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(4)
                        Color.clear.frame(height: 80)
                    }
                }
            }
        }
        .navigationTitle("Photos")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddPhotoSheet = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddPhotoSheet) {
            AddPhotoSheet(
                projectId: projectId,
                preselectedCategory: selectedCategory
            )
        }
        .alert("Delete Photo", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let photo = photoToDelete { appViewModel.deletePhoto(photo) }
            }
        } message: { Text("Permanently delete this photo?") }
    }
}

// MARK: - Photo Thumbnail
struct PhotoThumbnail: View {
    let photo: PhotoItem

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let imageData = photo.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 120)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color.appTerracotta.opacity(0.08))
                    .frame(height: 120)
                    .overlay(
                        VStack(spacing: 6) {
                            Image(systemName: photo.category.icon)
                                .font(.system(size: 24))
                                .foregroundColor(.appTerracotta.opacity(0.5))
                            Text(photo.category.rawValue)
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                    )
            }

            if !photo.caption.isEmpty {
                Text(photo.caption)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(4)
                    .padding(6)
            }
        }
        .cornerRadius(8)
    }
}

// MARK: - Add Photo Sheet
struct AddPhotoSheet: View {
    let projectId: UUID
    var preselectedCategory: PhotoCategory = .before
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: PhotoCategory
    @State private var caption = ""
    @State private var roomName = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false

    private var rooms: [Room] { appViewModel.rooms(for: projectId) }

    init(projectId: UUID, preselectedCategory: PhotoCategory = .before) {
        self.projectId = projectId
        self.preselectedCategory = preselectedCategory
        self._selectedCategory = State(initialValue: preselectedCategory)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Image picker area
                        Button { showImagePicker = true } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.cardBackground)
                                    .frame(height: 220)
                                    .shadow(color: Color.appText.opacity(0.07), radius: 8, x: 0, y: 2)

                                if let image = selectedImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 220)
                                        .cornerRadius(16)
                                        .clipped()
                                } else {
                                    VStack(spacing: 12) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 40))
                                            .foregroundColor(.appTerracotta.opacity(0.6))
                                        Text("Tap to select photo")
                                            .font(.appSubheadline())
                                            .foregroundColor(.appTextSecondary)
                                        Text("From camera or library")
                                            .font(.appCaption())
                                            .foregroundColor(.appTextSecondary)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // Category selector
                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Category") {
                                    Picker("Category", selection: $selectedCategory) {
                                        ForEach(PhotoCategory.allCases, id: \.self) { cat in
                                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                                        }
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                }
                                FormRow("Caption") {
                                    HSTextField(placeholder: "Describe this photo...", text: $caption)
                                }
                                FormRow("Room") {
                                    if rooms.isEmpty {
                                        HSTextField(placeholder: "Room name", text: $roomName)
                                    } else {
                                        Picker("Room", selection: $roomName) {
                                            Text("General").tag("")
                                            ForEach(rooms, id: \.name) { room in
                                                Text(room.name).tag(room.name)
                                            }
                                        }
                                        .pickerStyle(MenuPickerStyle())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                        .background(Color.warmBackground)
                                        .cornerRadius(12)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Save Photo", icon: "photo.badge.plus") {
                            var imageData: Data? = nil
                            if let img = selectedImage {
                                imageData = img.jpegData(compressionQuality: 0.7)
                            }
                            let photo = PhotoItem(
                                projectId: projectId,
                                roomName: roomName,
                                category: selectedCategory,
                                caption: caption,
                                imageData: imageData
                            )
                            appViewModel.addPhoto(photo)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Add Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appTerracotta)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePickerRepresentable(selectedImage: $selectedImage)
            }
        }
    }
}

// MARK: - UIImagePickerController Wrapper
struct ImagePickerRepresentable: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePickerRepresentable

        init(_ parent: ImagePickerRepresentable) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}
