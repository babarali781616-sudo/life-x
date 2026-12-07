import SwiftUI
import AppKit

@MainActor struct FaceStudio: View {
    init(current: StyleSnapshot) { self.current=current }
    let current: StyleSnapshot
    @EnvironmentObject private var profiles: StyleProfileSession
    @EnvironmentObject private var vm: WorkspaceModel
    @State private var manual = "Diamond"
    @State private var image: NSImage?
    @State private var points: [FacePoint] = []
    @State private var angular = false
    @State private var pointed = false
    @State private var result: (String,String)?
    private func apply(_ shape: String, estimate: Bool) {
        do { var p=current.profile; p.faceShape=shape; p.reassessFace=estimate; try profiles.save(p,replacing:current.revision); vm.toast("Face shape updated") }
        catch { vm.showError(error) }
    }
    var body: some View {
        Panel("Face shape analysis") {
            Text("Profile · \(current.profile.faceShape)\(current.profile.reassessFace ? " · provisional" : "")").font(.headline)
            StyleChoice(label:"Compare a shape",choices:FaceRules.shapes,value:$manual)
            ReferencePlate(plate:.face(manual),caption:manual)
            Text(FaceRules.styling(manual))
            Button("Use my manual selection") { apply(manual,estimate:false) }
        }.onAppear { manual=current.profile.faceShape }
        Panel("Photo-assisted proportions") {
            Text("Use an upright, front-facing photo with a level camera. Mark the visible points from left to right on the image. This photo is used in memory on this Mac.")
            Button("Choose local photo…") {
                do { if let bytes=try LocalLookImage.pick(), let picked=NSImage(data:bytes) { image=picked; points=[]; result=nil } }
                catch { vm.showError(error) }
            }
            if let image=image { photoCanvas(image) }
            if image != nil {
                Text(points.count < 8 ? "Mark \(points.count+1) of 8 · \(FaceRules.landmarks[points.count])" : "Eight landmarks marked")
                HStack {
                    Button("Undo point") { _=points.popLast(); result=nil }.disabled(points.isEmpty)
                    Button("Clear photo") { image=nil; points=[]; result=nil }
                }
                Toggle("Jaw corners appear angular in this photo",isOn:$angular)
                Toggle("Chin appears pointed in this photo",isOn:$pointed)
                Button("Estimate proportions") {
                    do { result=try FaceRules.estimate(points:points,angularJaw:angular,pointedChin:pointed) }
                    catch { vm.showError(error) }
                }.disabled(points.count != 8)
            }
            if let result=result {
                Text(result.0+" · photographic estimate").font(.headline)
                Text(result.1)
                Button("Use estimate pending reassessment") { manual=result.0; apply(result.0,estimate:true) }
            }
        }.onChange(of:angular) { _ in result=nil }.onChange(of:pointed) { _ in result=nil }
    }
    private func photoCanvas(_ photo: NSImage) -> some View {
        GeometryReader { g in
            let scale=min(g.size.width/max(1,photo.size.width),g.size.height/max(1,photo.size.height))
            let w=max(1,photo.size.width*scale), h=max(1,photo.size.height*scale)
            let left=(g.size.width-w)/2, top=(g.size.height-h)/2
            ZStack(alignment:.topLeading) {
                Image(nsImage:photo).resizable().frame(width:w,height:h).offset(x:left,y:top)
                ForEach(points.indices,id:\.self) { i in
                    Text("\(i+1)").font(.caption2.bold()).foregroundColor(.white).padding(3).background(Circle().fill(Color.black))
                        .position(x:left+w*points[i].x,y:top+w*points[i].y)
                }
            }.frame(width:g.size.width,height:g.size.height).contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance:0).onEnded { v in
                let x=v.location.x-left, y=v.location.y-top
                guard points.count<8, (0...w).contains(x), (0...h).contains(y) else { return }
                points.append(FacePoint(x:x/w,y:y/w)); result=nil
            })
        }.frame(height:300)
    }
}

@MainActor struct AppearanceStudio: View {
    init(room: LooksRoom, profile: StyleProfile, data: LooksData) { self.room=room; self.profile=profile; self.data=data }
    let room: LooksRoom
    let profile: StyleProfile
    let data: LooksData
    @EnvironmentObject private var book: LooksSession
    @State private var choice = ""
    @State private var compare = ""
    @State private var angle = "Front"
    @State private var focus = "Cheek line"
    @State private var hue = "Matte brown"
    private var tags: [String] {
        switch room {
        case .hair: return LooksLibrary.hairTags(profile,data)
        case .beard: return [profile.faceShape,data.growth,data.beardPreference,data.maintenance]
        default: return [profile.faceShape]
        }
    }
    private var ranked: [LookReference] {
        LooksLibrary.ranked(room == .hair ? LooksLibrary.hair : room == .beard ? LooksLibrary.beard : LooksLibrary.eyewear,for:tags)
    }
    private func setting(_ title: String,_ options: [String],_ kp: WritableKeyPath<LooksData,String>) -> some View {
        StyleChoice(label:title,choices:options,value:Binding(get:{data[keyPath:kp]},set:{ value in book.change { $0[keyPath:kp]=value } }))
    }
    var body: some View {
        Panel(room.rawValue) {
            if room == .hair {
                hairControls
            } else if room == .beard {
                setting("Natural growth",["Unspecified","Sparse","Patchy","Even","Chin dominant","Full"],\.growth)
                setting("Preference",["Open to options","Clean","Short","Long"],\.beardPreference)
            } else {
                Text("For \(profile.faceShape) proportions, compare \(ranked[0].name.lowercased()) and \(ranked[1].name.lowercased()) frames. \(profile.complexion.isEmpty ? "Try each colour in daylight." : "With your recorded \(profile.complexion.lowercased()) complexion, compare warm browns with charcoal or black in daylight.")")
                Text("Shared colour profile · "+(profile.undertone.isEmpty ? "undertone unconfirmed" : profile.undertone)+" · compare "+profile.frameFinishes.joined(separator:", "))
                StyleChoice(label:"Frame finish",choices:["Matte brown","Medium brown","Charcoal","Black","Silver","Gold","Gunmetal","Tortoiseshell"],value:$hue)
            }
            Text("Suggested first · \(ranked[0].name)").font(.headline)
            Text(ranked[0].instruction)
            if let chosen=data.selected[room.rawValue] { Text("Your selection · "+chosen).foregroundColor(Ink.dim) }
        }
        Panel("Reference comparison") {
            if room == .hair { StyleChoice(label:"View",choices:["Front","Side","Back"],value:$angle) }
            if room == .beard { StyleChoice(label:"Detail",choices:["Cheek line","Neckline","Sideburns","Moustache","Length"],value:$focus) }
            LazyVGrid(columns:[GridItem(.adaptive(minimum:190),spacing:12)],alignment:.leading) {
                comparison(label:"Try",binding:$choice)
                comparison(label:"Compare",binding:$compare)
            }
            if room == .beard { Text(beardDetail) }
            if room == .frames { Text("Temples should follow your head without splaying. Check bridge contact, lens depth when smiling, thickness and weight after ten minutes.") }
            let entry=ranked.first { $0.name == choice } ?? ranked[0]
            HStack {
                Button("Use \(entry.name)") {
                    book.change {
                        let selected = entry.name + (room == .frames ? " · "+hue : "")
                        $0.selected[room.rawValue]=selected
                        $0.record(room == .hair ? .hair : room == .beard ? .beard : .grooming,selected)
                    }
                }
                if room == .hair { Button("Copy barber instructions") { copyStyleText(entry.name+"\n"+entry.instruction) } }
            }
        }.onAppear { choice=ranked[0].name; compare=ranked[1].name }
    }
    @ViewBuilder private var hairControls: some View {
        LazyVGrid(columns:[GridItem(.adaptive(minimum:210))],alignment:.leading) {
            setting("Hairline",["Unspecified","Receding","Even"],\.hairline)
            setting("Density",["Unspecified","Thinning","Medium","Thick"],\.density)
            setting("Texture",["Unspecified","Straight","Wavy","Curly","Coily"],\.texture)
            setting("Length",["Unspecified","Short","Medium","Long"],\.hairLength)
            setting("Upkeep",["Low","Moderate","Higher"],\.maintenance)
        }
        Text("Hairline and density here describe haircut preferences. For concerns about ongoing hair loss, discuss medical care separately with a clinician.").font(.caption).foregroundColor(Ink.dim)
    }
    private func comparison(label: String,binding: Binding<String>) -> some View {
        let entry=ranked.first { $0.name == binding.wrappedValue } ?? ranked[0]
        let plate: StylePlate = room == .hair ? .hair(entry.name,angle) : room == .beard ? .beard(entry.name,focus) : .glasses(entry.name,hue)
        return VStack(alignment:.leading,spacing:8) {
            StyleChoice(label:label,choices:ranked.map(\.name),value:binding)
            ReferencePlate(plate:plate,caption:entry.name+" · "+(room == .hair ? angle : room == .beard ? focus : hue))
            Text(entry.instruction).font(.callout)
        }.padding(10)
    }
    private var beardDetail: String {
        switch focus {
        case "Neckline": return "Look straight ahead. Follow the natural curve under the jaw and tidy below it in small steps."
        case "Sideburns": return "Blend from the hair guard into the beard guard in gradual steps."
        case "Moustache": return "Comb down and trim only the hairs crossing the upper lip."
        case "Length": return "Start one guard longer than planned. Comb, check from the side, then shorten in small steps."
        default: return "Follow your natural cheek edge and remove only the isolated hairs above it."
        }
    }
}
