import SwiftUI

// MARK: - Notes View
struct NotesView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var showAddNote = false
    @State private var noteToDelete: NoteEntry?
    @State private var showDeleteAlert = false
    @State private var selectedCategory: NoteCategory? = nil

    private var notes: [NoteEntry] {
        let all = appViewModel.notes(for: projectId)
        let filtered = selectedCategory == nil ? all : all.filter { $0.category == selectedCategory }
        return filtered.sorted { ($0.isPinned && !$1.isPinned) || ($0.isPinned == $1.isPinned && $0.date > $1.date) }
    }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CategoryFilterChip(label: "All", icon: "note.text", isSelected: selectedCategory == nil) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedCategory = nil
                            }
                        }
                        ForEach(NoteCategory.allCases, id: \.self) { cat in
                            CategoryFilterChip(label: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = cat
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                if notes.isEmpty {
                    Spacer()
                    EmptyStateView(icon: "note.text", title: "No Notes",
                                  message: "Add notes about your design ideas, colors, and plans.",
                                  buttonTitle: "Add Note", action: { showAddNote = true })
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(notes) { note in
                                NoteCard(note: note)
                                    .contextMenu {
                                        Button {
                                            appViewModel.toggleNotePinned(note)
                                        } label: {
                                            Label(note.isPinned ? "Unpin" : "Pin", systemImage: note.isPinned ? "pin.slash" : "pin")
                                        }
                                        Button(role: .destructive) {
                                            noteToDelete = note
                                            showDeleteAlert = true
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                            Color.clear.frame(height: 80)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                    }
                }
            }
        }
        .navigationTitle("Notes")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddNote = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddNote) { AddNoteView(projectId: projectId) }
        .alert("Delete Note", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let note = noteToDelete { appViewModel.deleteNote(note) }
            }
        } message: { Text("Permanently delete this note?") }
    }
}

// MARK: - Note Card
struct NoteCard: View {
    let note: NoteEntry

    var body: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    HStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(note.category.color.opacity(0.12))
                                .frame(width: 30, height: 30)
                            Image(systemName: note.category.icon)
                                .font(.system(size: 13))
                                .foregroundColor(note.category.color)
                        }
                        Text(note.category.rawValue)
                            .font(.appCaption())
                            .foregroundColor(note.category.color)
                    }
                    Spacer()
                    if note.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.appTerracotta)
                    }
                    Text(note.date.appFormatted())
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
                Text(note.title)
                    .font(.appSubheadline())
                    .foregroundColor(.appText)
                Text(note.content)
                    .font(.appBody())
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(4)
            }
        }
    }
}

// MARK: - Add Note
struct AddNoteView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var content = ""
    @State private var category: NoteCategory = .general
    @State private var isPinned = false
    @State private var showValidationAlert = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Category selector
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(NoteCategory.allCases, id: \.self) { cat in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            category = cat
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: cat.icon)
                                                .font(.system(size: 13))
                                            Text(cat.rawValue)
                                                .font(.system(size: 13, weight: category == cat ? .semibold : .regular, design: .rounded))
                                        }
                                        .foregroundColor(category == cat ? .white : cat.color)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(category == cat ? cat.color : cat.color.opacity(0.1))
                                        .cornerRadius(20)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 4)
                        }

                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Title") {
                                    HSTextField(placeholder: "e.g. Wall color ideas", text: $title)
                                }
                                FormRow("Content") {
                                    ZStack(alignment: .topLeading) {
                                        if content.isEmpty {
                                            Text("Write your notes here...")
                                                .font(.appBody())
                                                .foregroundColor(.appTextSecondary)
                                                .padding(16)
                                        }
                                        TextEditor(text: $content)
                                            .font(.appBody())
                                            .frame(minHeight: 140)
                                            .padding(12)
                                    }
                                    .background(Color.warmBackground)
                                    .cornerRadius(12)
                                }
                                Toggle(isOn: $isPinned) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "pin.fill")
                                            .foregroundColor(.appTerracotta)
                                        Text("Pin this note")
                                            .font(.appBody())
                                            .foregroundColor(.appText)
                                    }
                                }
                                .toggleStyle(SwitchToggleStyle(tint: .appTerracotta))
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Save Note", icon: "note.text.badge.plus") {
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let note = NoteEntry(
                                projectId: projectId,
                                title: title.trimmingCharacters(in: .whitespaces),
                                content: content,
                                category: category,
                                isPinned: isPinned
                            )
                            appViewModel.addNote(note)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appTerracotta)
                }
            }
            .alert("Title Required", isPresented: $showValidationAlert) {
                Button("OK") {}
            } message: {
                Text("Please enter a note title.")
            }
        }
    }
}

// MARK: - Ideas View
struct IdeasView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var showAddIdea = false
    @State private var selectedStyle: DesignStyle? = nil
    @State private var showFavoritesOnly = false
    @State private var ideaToDelete: Idea?
    @State private var showDeleteAlert = false

    private var ideas: [Idea] {
        var all = appViewModel.ideas(for: projectId)
        if showFavoritesOnly { all = all.filter { $0.isFavorite } }
        if let style = selectedStyle { all = all.filter { $0.style == style } }
        return all.sorted { ($0.isFavorite && !$1.isFavorite) || ($0.isFavorite == $1.isFavorite && $0.date > $1.date) }
    }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Style filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CategoryFilterChip(label: "All", icon: "lightbulb", isSelected: selectedStyle == nil) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedStyle = nil
                            }
                        }
                        ForEach(DesignStyle.allCases, id: \.self) { style in
                            CategoryFilterChip(label: style.rawValue, icon: style.icon, isSelected: selectedStyle == style) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedStyle = style
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                // Favorites toggle
                HStack {
                    Toggle(isOn: $showFavoritesOnly) {
                        Label("Favorites only", systemImage: "heart.fill")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .appTerracotta))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

                if ideas.isEmpty {
                    Spacer()
                    EmptyStateView(icon: "lightbulb", title: "No Ideas",
                                  message: "Save your interior design ideas and inspiration.",
                                  buttonTitle: "Add Idea", action: { showAddIdea = true })
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(ideas) { idea in
                                IdeaCard(idea: idea)
                                    .contextMenu {
                                        Button {
                                            appViewModel.toggleIdeaFavorite(idea)
                                        } label: {
                                            Label(idea.isFavorite ? "Remove Favorite" : "Add to Favorites",
                                                  systemImage: idea.isFavorite ? "heart.slash" : "heart")
                                        }
                                        Button(role: .destructive) {
                                            ideaToDelete = idea
                                            showDeleteAlert = true
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal, 20)
                        Color.clear.frame(height: 80)
                    }
                }
            }
        }
        .navigationTitle("Ideas")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddIdea = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddIdea) { AddIdeaView(projectId: projectId) }
        .alert("Delete Idea", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let idea = ideaToDelete { appViewModel.deleteIdea(idea) }
            }
        } message: { Text("Permanently delete this idea?") }
    }
}

// MARK: - Idea Card
struct IdeaCard: View {
    let idea: Idea
    @EnvironmentObject var appViewModel: AppViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Visual header
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [idea.style.color.opacity(0.3), idea.style.color.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 90)

                VStack(spacing: 6) {
                    Image(systemName: idea.style.icon)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(idea.style.color)
                    Text(idea.style.rawValue)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(idea.style.color)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(idea.title)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.appText)
                        .lineLimit(2)
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            appViewModel.toggleIdeaFavorite(idea)
                        }
                    } label: {
                        Image(systemName: idea.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 14))
                            .foregroundColor(idea.isFavorite ? .red : .appTextSecondary)
                    }
                }
                Text(idea.description)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(3)

                if !idea.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(idea.tags, id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10, design: .rounded))
                                    .foregroundColor(.appOlive)
                            }
                        }
                    }
                }
            }
            .padding(10)
        }
        .background(Color.cardBackground)
        .cornerRadius(14)
        .shadow(color: Color.appText.opacity(0.07), radius: 8, x: 0, y: 2)
        .clipped()
    }
}

// MARK: - Add Idea
struct AddIdeaView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var style: DesignStyle = .modern
    @State private var tagsText = ""
    @State private var isFavorite = false
    @State private var showValidationAlert = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Style selector
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(DesignStyle.allCases, id: \.self) { s in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            style = s
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            ZStack {
                                                Circle()
                                                    .fill(style == s ? s.color : s.color.opacity(0.1))
                                                    .frame(width: 46, height: 46)
                                                Image(systemName: s.icon)
                                                    .font(.system(size: 18))
                                                    .foregroundColor(style == s ? .white : s.color)
                                            }
                                            Text(s.rawValue)
                                                .font(.system(size: 10, weight: style == s ? .semibold : .regular, design: .rounded))
                                                .foregroundColor(style == s ? s.color : .appTextSecondary)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 4)
                        }

                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Idea Title") {
                                    HSTextField(placeholder: "e.g. Gallery wall with brass frames", text: $title)
                                }
                                FormRow("Description") {
                                    ZStack(alignment: .topLeading) {
                                        if description.isEmpty {
                                            Text("Describe your idea in detail...")
                                                .font(.appBody())
                                                .foregroundColor(.appTextSecondary)
                                                .padding(16)
                                        }
                                        TextEditor(text: $description)
                                            .font(.appBody())
                                            .frame(minHeight: 100)
                                            .padding(12)
                                    }
                                    .background(Color.warmBackground)
                                    .cornerRadius(12)
                                }
                                FormRow("Tags (comma-separated)") {
                                    HSTextField(placeholder: "e.g. wall, decor, art", text: $tagsText)
                                }
                                Toggle(isOn: $isFavorite) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "heart.fill")
                                            .foregroundColor(.red)
                                        Text("Save as favorite")
                                            .font(.appBody())
                                            .foregroundColor(.appText)
                                    }
                                }
                                .toggleStyle(SwitchToggleStyle(tint: .red))
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Save Idea", icon: "lightbulb.fill") {
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let tags = tagsText.split(separator: ",")
                                .map { $0.trimmingCharacters(in: .whitespaces) }
                                .filter { !$0.isEmpty }
                            let idea = Idea(
                                projectId: projectId,
                                title: title.trimmingCharacters(in: .whitespaces),
                                description: description,
                                tags: tags,
                                style: style,
                                isFavorite: isFavorite
                            )
                            appViewModel.addIdea(idea)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("New Idea")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appTerracotta)
                }
            }
            .alert("Title Required", isPresented: $showValidationAlert) {
                Button("OK") {}
            } message: {
                Text("Please enter an idea title.")
            }
        }
    }
}
