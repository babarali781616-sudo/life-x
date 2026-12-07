import SwiftUI

enum StyleRoom: String, CaseIterable { case profile = "Profile", body = "Body shape", fit = "Clothing fit", tailor = "Tailor assistant", colour = "Colour studio", seasonal = "Seasonal fashion", wardrobe = "Wardrobe", stylist = "Personal stylist", radar = "Fashion Radar X", lifestyle = "Shopping & calendar", looks = "LOOKS X" }
enum LooksRoom: String, CaseIterable {
    case overview = "LOOKS X Dashboard", face = "Face Shape Analysis", hair = "Hairstyle Studio", beard = "Beard Studio", skin = "Skin & Complexion", frames = "Eyewear Studio"
    case physique = "Physique & Posture", hygiene = "Hygiene & Grooming", scent = "Fragrance Guide", routine = "Daily Routine", journal = "Progress Journal", shop = "Personal Shopping List"
}

@MainActor struct StyleWorkbench: View {
    @EnvironmentObject private var profiles: StyleProfileSession
    @StateObject private var book = LooksSession()
    @State private var room = StyleRoom.profile
    @State private var stylistDraft:WardrobeOutfit?
    @State private var looks = LooksRoom.overview
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            Panel {
                ViewThatFits(in:.horizontal) {
                    Picker("STYLE X",selection:$room) { roomOptions }.pickerStyle(.segmented).labelsHidden().fixedSize()
                    Picker("STYLE X",selection:$room) { roomOptions }.pickerStyle(.menu)
                }
                if room == .looks {
                    Picker("LOOKS X",selection:$looks) { ForEach(LooksRoom.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
                }
            }
            if room == .profile { StyleDashboard() }
            else if let current = profiles.snapshot {
                if room == .body { BodyLab(current:current) }
                else if room == .fit { FitStudio(profile:current.profile) }
                else if let data = book.state?.data {
                    if room == .colour || room == .seasonal || room == .wardrobe || room == .stylist || room == .radar || room == .lifestyle { ColourWorkspace(seasonal:room == .seasonal, wardrobe:room == .wardrobe || room == .stylist || room == .radar || room == .lifestyle, stylist:room == .stylist, radar:room == .radar, lifestyle:room == .lifestyle, wardrobeDraft:room == .stylist ? stylistDraft:nil, openStylist:{ draft in
                        stylistDraft=draft;room = .stylist
                    }).id(room).frame(minHeight: 720, idealHeight: 800) }
                    else if room == .tailor { TailorStudio(profile:current.profile,cards:data.cards) }
                    else { looksPage(current,data) }
                } else { Button("Retry opening LOOKS X",action:book.open) }
            } else {
                Text(profiles.error ?? "Opening style profile…")
                Button("Reload profile",action:profiles.reload)
            }
        }.onChange(of:room){newRoom in if newRoom != .stylist {stylistDraft=nil}}
        .environmentObject(book)
        .onAppear { profiles.reload(); if book.state == nil { book.open() } }
        .alert("LOOKS X",isPresented:Binding(get:{book.message != nil},set:{if !$0 {book.message=nil}})) {
            Button("OK") { book.message = nil }
        } message: { Text(book.message ?? "") }
    }
    @ViewBuilder private var roomOptions: some View { ForEach(StyleRoom.allCases,id:\.self) { Text($0.rawValue).tag($0) } }
    @ViewBuilder private func looksPage(_ p: StyleSnapshot,_ d: LooksData) -> some View {
        switch looks {
        case .overview: LooksOverview(profile:p.profile,data:d,route:$looks)
        case .face: FaceStudio(current:p)
        case .hair,.beard,.frames: AppearanceStudio(room:looks,profile:p.profile,data:d).id(looks)
        case .skin: SkinStudio(profile:p.profile,data:d)
        case .physique: PostureStudio(profile:p.profile,data:d)
        case .hygiene: HygieneStudio(data:d)
        case .scent: FragranceStudio(data:d)
        case .routine: RoutineStudio(data:d)
        case .journal: ProgressStudio(data:d)
        case .shop: ShoppingStudio(data:d)
        }
    }
}
