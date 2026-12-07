import SwiftUI
import Charts

extension Color {
    static let mintAccent = Color(red:0.13,green:0.69,blue:0.56)
    static let emberAccent = Color(red:0.91,green:0.43,blue:0.25)
}
struct SuitePanel<Content: View>: View {
    private let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View { content.padding(20).frame(maxWidth:.infinity,alignment:.leading).lifeGlass() }
}
struct SuiteMetric: View {
    let title: String
    let value: String
    let detail: String
    var tint: Color = .mintAccent
    var body: some View { SuitePanel { VStack(alignment:.leading,spacing:8) { Text(title.uppercased()).font(.caption.weight(.semibold)).foregroundColor(.secondary); Text(value).font(.system(size:28,weight:.semibold,design:.rounded)).foregroundColor(tint); Text(detail).font(.caption).foregroundColor(.secondary) } } }
}
struct PageTitle: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    var body: some View { VStack(alignment:.leading,spacing:7) { Text(eyebrow.uppercased()).font(.caption.weight(.bold)).tracking(2).foregroundColor(.secondary); Text(title).font(.system(size:32,weight:.bold,design:.rounded)); Text(subtitle).foregroundColor(.secondary) }.padding(.bottom,8) }
}
struct Screen<Content: View>: View {
    private let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View { ScrollView { VStack(alignment:.leading,spacing:18) { content }.padding(28).frame(maxWidth:1150) }.frame(maxWidth:.infinity,maxHeight:.infinity).background(GlassBackdrop()).buttonStyle(SquareStyle()) }
}
struct RankView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        Screen {
            PageTitle(eyebrow:"Personal progress",title:"Earn your consistency.",subtitle:"Private ranks. No online leaderboard, calorie-burn competition or punishment.")
            HStack { SuiteMetric(title:"Current rank",value:SuiteDay.rank(store.data.xp),detail:"Both apps share this rank"); SuiteMetric(title:"Experience",value:"\(store.data.xp) XP",detail:"Next milestone: \(SuiteDay.nextRank(store.data.xp)) XP") }
            SuitePanel {
                VStack(alignment:.leading,spacing:14) {
                    ProgressView(value:Double(min(store.data.xp,SuiteDay.nextRank(store.data.xp))),total:Double(SuiteDay.nextRank(store.data.xp))).tint(.mintAccent)
                    Text("Bronze 0  ·  Silver 500  ·  Gold 2,000  ·  Platinum 5,000  ·  Diamond 10,000").font(.callout)
                    Text("Routine check: 5 XP (up to 20/day). Completed workout: 50 XP, once per day. Planned recovery day: 30 XP. Food logging: 10 XP/day. Editing or re-saving never duplicates awards. Optional gaming earns no XP.").foregroundColor(.secondary)
                    Text("Ranks reflect your own records, not muscle gained. Unchecking or deleting a record reverses its points. Rest, meals and sleep are never punishments.").font(.caption).foregroundColor(.secondary)
                }
            }
            SuitePanel {
                VStack(alignment:.leading) {
                    Text("Last 14 days · routine checks").font(.headline)
                    Chart(0..<14,id:\.self) { offset in
                        let date = Calendar.current.date(byAdding:.day,value:offset-13,to:Date())!
                        BarMark(x:.value("Date",date,unit:.day),y:.value("Checks",store.data.checks[SuiteDay.key(date),default:[]].count)).foregroundStyle(Color.mintAccent)
                    }.frame(height:200)
                }
            }
        }
    }
}
struct SuiteSettings: View {
    @EnvironmentObject var store: Store
    @State private var preferences = SuitePreferences()
    @State private var saved = false
    var body: some View {
        Screen {
            PageTitle(eyebrow:"Preferences",title:"Built around your day.",subtitle:"Offline storage shared by Discipline X and Lift X on this Mac.")
            SuitePanel {
                VStack(alignment:.leading,spacing:16) {
                    Picker("Appearance",selection:$preferences.theme) { ForEach(["System","Light","Dark"],id:\.self) { Text($0) } }.frame(width:280)
                    number("Training-day target (kcal)",$preferences.trainingCalories)
                    number("Rest-day target (kcal)",$preferences.restCalories)
                    number("Protein target (g)",$preferences.protein)
                    number("Current body weight (kg)",$preferences.bodyWeight)
                    Button("Save preferences") { saved = store.change { $0.preferences = preferences } }.buttonStyle(SquareStyle(selected: true))
                    if saved { Text("Saved in both apps.").font(.caption).foregroundColor(.mintAccent) }
                    Text("Targets are editable starting points from your plan, not a measured calorie requirement. Exercise estimates are shown separately and never automatically subtracted from food.").font(.caption).foregroundColor(.secondary)
                }
            }
            SuitePanel { VStack(alignment:.leading,spacing:12) { Text("Your data, your copy").font(.headline); Text("Export regular backups. Restore replaces BOTH apps' records and creates a safety copy first.").foregroundColor(.secondary); HStack { Button("Export backup…") { store.exportBackup() }; Button("Restore backup…") { store.importBackup() } } } }
            SuitePanel { VStack(alignment:.leading,spacing:8) { Text("Babar Suite · 1.0").font(.headline); Text("Native SwiftUI · macOS 13+ · no account, ads, analytics or external packages. Close the window to keep menu-bar focus access; Quit ends the app. macOS notification delivery depends on permission, sleep and Focus settings.").foregroundColor(.secondary); Text("Stored locally in ~/Library/Application Support/BabarSuite. No iCloud sync or app/site blocking in this version.").font(.caption).foregroundColor(.secondary) } }
        }.onAppear { preferences = store.data.preferences }
    }
    func number(_ title: String,_ binding: Binding<Double>) -> some View { HStack { Text(title).frame(width:250,alignment:.leading); TextField(title,value:binding,format:.number).textFieldStyle(.roundedBorder).frame(width:120) } }
}

struct InlineError: View {
    @EnvironmentObject var store: Store
    var body: some View {
        if let message = store.error {
            HStack { Text(message).font(.caption).foregroundColor(.red); Spacer(); Button("Dismiss") { store.error = nil } }
                .padding(10).background(Color.red.opacity(0.07)).cornerRadius(12)
        }
    }
}
