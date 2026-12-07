import AppKit
import SwiftUI
import WebKit
import UserNotifications
import UniformTypeIdentifiers

@MainActor struct ColourWorkspace: NSViewRepresentable {
    var seasonal = false
    var wardrobe = false
    var stylist = false
    var radar = false
    var lifestyle = false
    @EnvironmentObject var suite:Store
    var wardrobeDraft: WardrobeOutfit? = nil
    var openStylist: ((WardrobeOutfit)->Void)? = nil
    @EnvironmentObject var profiles: StyleProfileSession
    @EnvironmentObject var book: LooksSession
    @EnvironmentObject var vm: WorkspaceModel
    @Environment(\.colorScheme) var scheme
    @Environment(\.accessibilityReduceMotion) var reducedMotion
    @Environment(\.accessibilityReduceTransparency) var reducedTransparency
    @AppStorage("lifex.glass.amount") var glass = GlassDefaults.amount
    @AppStorage("lifex.glass.motion") var motion = GlassDefaults.motion

    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.userContentController.addScriptMessageHandler(context.coordinator, contentWorld: .page, name: "colour")
        let web = WKWebView(frame: .zero, configuration: config)
        web.uiDelegate = context.coordinator
        web.navigationDelegate = context.coordinator
        web.allowsMagnification = true
        if let url = entry {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            web.loadHTMLString("<p>The bundled ColourStudio folder is missing. Rebuild the application from its complete source package.</p>", baseURL:nil)
        }
        return web
    }
    var entry: URL? { Bundle.main.url(forResource:lifestyle ? "shopping" : radar ? "radar" : stylist ? "stylist" : wardrobe ? "wardrobe" : seasonal ? "seasonal" : "index", withExtension:"html", subdirectory:"ColourStudio") }
    private var scheduleActivities: [[String: Any]] {
        let pattern = "presentation|exam|quiz|practical|interview|group meeting|gym|workout|training|university event"
        let routines = suite.data.tasks.filter { $0.title.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil }
        let blocks: [[String:Any]] = routines.map { task in
            ["id": "routine/"+task.id, "title": task.title, "weekend": task.weekend,
             "time": String(format:"%02d:%02d", task.start/60, task.start%60)]
        }
        let workouts: [[String:Any]] = suite.data.workouts.map {
            ["id": "workout/"+$0.day, "title": "Gym · "+$0.name, "time": "", "day": $0.day]
        }
        return blocks + workouts
    }
    func updateNSView(_ web: WKWebView, context: Context) {
        let coordinator = context.coordinator
        coordinator.owner = self
        var signature = [profiles.snapshot?.revision?.uuidString ?? "", book.state?.revision.uuidString ?? "",
                         String(glass), String(motion), String(reducedTransparency), String(reducedMotion), scheme == .dark ? "dark" : "light"].joined(separator:"/")
        if lifestyle || stylist {
            let courseChanges=vm.data.courses.filter{!$0.archived}.map{ c in
                c.id+c.name+c.schedule.map{p in p.id+String(p.weekday)+p.time}.joined(separator:";")
            }.joined(separator:"/")
            let other=try? JSONSerialization.data(withJSONObject:scheduleActivities,options:[.sortedKeys])
            signature += vm.today+courseChanges+String(other?.hashValue ?? 0)
            if lifestyle {signature += (suite.data.checks[vm.today] ?? []).joined(separator:"/")}
        }
        if signature != coordinator.signature {
            coordinator.signature = signature
            web.evaluateJavaScript("window.ColourUI && window.ColourUI.refresh()", completionHandler:nil)
        }
    }
    static func dismantleNSView(_ web: WKWebView, coordinator: Coordinator) {
        web.configuration.userContentController.removeScriptMessageHandler(forName:"colour", contentWorld:.page)
        web.navigationDelegate = nil
        web.uiDelegate = nil
        coordinator.radarTask?.cancel()
        coordinator.portrait = nil
    }

    @MainActor final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandlerWithReply {
        var owner: ColourWorkspace
        var signature = ""
        var retailBusy=false, lastRetail=Date.distantPast
        var digestSending=false
        var radarTask:Task<Void,Never>?
        var portrait: Data?
        init(_ owner: ColourWorkspace) { self.owner = owner }
        func webView(_ webView:WKWebView,runOpenPanelWith parameters:WKOpenPanelParameters,initiatedByFrame frame:WKFrameInfo,completionHandler:@escaping ([URL]?)->Void) {
            guard owner.wardrobe,frame.isMainFrame,frame.request.url?.standardizedFileURL==owner.entry?.standardizedFileURL else {completionHandler(nil);return}
            let p=NSOpenPanel();p.canChooseDirectories=false;p.allowsMultipleSelection=parameters.allowsMultipleSelection
            p.allowedContentTypes=[UTType.jpeg,UTType.png]+[UTType(filenameExtension:"webp")].compactMap{$0}
            completionHandler(p.runModal() == .OK ? p.urls:nil)
        }
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let url = action.request.url
            let allowed = url?.isFileURL == true && url?.standardizedFileURL == owner.entry?.standardizedFileURL
            decisionHandler(allowed && action.targetFrame?.isMainFrame == true ? .allow : .cancel)
        }
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage,
                                   replyHandler: @escaping (Any?, String?) -> Void) {
            guard message.frameInfo.isMainFrame, let entry = owner.entry,
                  message.frameInfo.request.url?.standardizedFileURL == entry.standardizedFileURL,
                  let body = message.body as? [String:Any], let action = body["action"] as? String else {
                replyHandler(nil,"The local colour workspace is unavailable."); return
            }
            if owner.lifestyle,action=="shopRetail" {
                guard !retailBusy,Date().timeIntervalSince(lastRetail)>=8,let url=body["url"] as? String else{replyHandler(nil,"Allow a few seconds between retailer checks.");return}
                retailBusy=true;lastRetail=Date()
                Task {defer{retailBusy=false};do {
                    let offers=try await RadarTransfer.shared.retail(url)
                    replyHandler(try JSONSerialization.jsonObject(with:JSONEncoder().encode(offers)),nil)
                }catch{replyHandler(nil,error.localizedDescription)}}
                return
            }
            if owner.lifestyle,action=="shopAlerts" || action=="shopSchedule" {
                Task {do {
                    if action=="shopAlerts"{replyHandler(try await UNUserNotificationCenter.current().requestAuthorization(options:[.alert]),nil)}
                    else {
                        guard let settings=owner.book.state?.data.lifestylePlanner?.settings else{throw StyleProfileIssue("Open the planner.")}
                        let records=try JSONDecoder().decode([LifestyleServices.Reminder].self,from:JSONSerialization.data(withJSONObject:body["rows"] ?? []))
                        try await LifestyleServices.reminders(records,settings:settings);replyHandler(true,nil)
                    }
                }catch{replyHandler(nil,error.localizedDescription)}}
                return
            }
            if owner.radar, action=="radarRefresh" {
                guard radarTask == nil, let radar=owner.book.state?.data.fashionRadar else {replyHandler(nil,"Research is busy.");return}
                if let last=radar.history.last(where:{["Feed verified","Feed checked","Feed failed","Cancelled"].contains($0.outcome)}),
                   let date=ISO8601DateFormatter().date(from:last.timestamp), Date().timeIntervalSince(date)<60 {replyHandler(nil,"Allow a minute between publisher requests.");return}
                radarTask=Task {
                    defer {radarTask=nil}
                    var summaries:[String]=[], completed=0
                    for publisher in RadarPublisher.allCases {
                        if Task.isCancelled {break}
                        let progress=publisher.rawValue
                        message.webView?.callAsyncJavaScript("window.radarProgress?.(source)",arguments:["source":progress],in:nil,in:.page,completionHandler:nil)
                        do {
                            let leads=try await RadarTransfer.shared.fetch(publisher)
                            try Task.checkCancellation()
                            guard owner.book.change({d in
                                guard var r=d.fashionRadar else{throw StyleProfileIssue("Reopen Radar.")}
                                if leads.isEmpty {r.log("Feed checked",progress+" · no relevant headlines in this issue.")}
                                else {try r.merge(leads,publisher:progress)}
                                d.fashionRadar=r
                            }) else{throw StyleProfileIssue("The research could not be saved.")}
                            completed+=1;summaries.append(progress+" · "+String(leads.count)+" relevant headlines")
                        } catch {
                            if Task.isCancelled {break}
                            let reason=String(error.localizedDescription.prefix(300))
                            _=owner.book.change{$0.fashionRadar?.log("Feed failed",progress+" · "+reason)}
                            summaries.append(progress+" · "+reason)
                        }
                    }
                    if Task.isCancelled {
                        _=owner.book.change{$0.fashionRadar?.log("Cancelled","Remaining source checks cancelled.")}
                        replyHandler(nil,"Refresh cancelled. Completed checks remain in history.")
                    } else if completed==0 {replyHandler(nil,summaries.joined(separator:" / "))}
                    else {replyHandler(summaries.joined(separator:" / "),nil)}
                }
                return
            }
            if owner.radar,action=="radarAlerts" {
                Task {
                    do {
                        let granted=try await UNUserNotificationCenter.current().requestAuthorization(options:[.alert])
                        replyHandler(granted,nil)
                    } catch {replyHandler(nil,error.localizedDescription)}
                }
                return
            }
            if owner.stylist,["providerStatus","providerConfigure","providerTest","providerRank","providerOn","providerOff","providerForget"].contains(action) {
                Task {do {replyHandler(try await StylistConnection.handle(action,body,web:message.webView),nil)} catch {replyHandler(nil,error.localizedDescription)}}
                return
            }
            if action=="wardrobeCommand",owner.wardrobe {
                Task {
                    do {
                        let cmd=try decode(WardrobeCommand.self,body)
                        guard let raw=body["rev"] as? String,let rev=UUID(uuidString:raw) else{throw StyleProfileIssue("Missing wardrobe revision.")}
                        try await owner.book.changeWardrobe(cmd,expected:rev,encodedMedia:body["media"] ?? [])
                        replyHandler(true,nil)
                    } catch {replyHandler(nil,error.localizedDescription)}
                }
                return
            }
            if action == "liveWeather", owner.seasonal || owner.lifestyle {
                guard let city=body["city"] as? String, let (lat,lon)=SeasonalWeather.cities[city],
                      let url=URL(string:"https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m") else { replyHandler(nil,"Choose a supported city."); return }
                Task {
                    do {
                        let config=URLSessionConfiguration.ephemeral
                        config.timeoutIntervalForRequest=8
                        let session=URLSession(configuration:config)
                        defer {session.finishTasksAndInvalidate()}
                        let (data,response)=try await session.data(from:url)
                        guard (response as? HTTPURLResponse)?.statusCode == 200 else {throw StyleProfileIssue("Weather unavailable. Enter conditions manually.")}
                        replyHandler(try SeasonalWeather.observation(data),nil)
                    } catch { replyHandler(nil,"Weather unavailable. Manual conditions are still available.") }
                }
                return
            }
            do { replyHandler(try execute(action,body), nil) } catch { replyHandler(nil,error.localizedDescription) }
        }
        private func decode<T:Decodable>(_ type:T.Type, _ body:[String:Any]) throws -> T {
            guard let value = body["value"] as? [String:Any] else { throw StyleProfileIssue("Missing record.") }
            return try JSONDecoder().decode(type,from:JSONSerialization.data(withJSONObject:value))
        }
        private func exportAsset(_ data:Data,mime:String,name:String)throws -> Bool {
            let panel=NSSavePanel(),type=UTType(mimeType:mime) ?? .data
            panel.allowedContentTypes=[type];panel.nameFieldStringValue=name+"."+(type.preferredFilenameExtension ?? "bin")
            guard panel.runModal() == .OK,let url=panel.url else{return false}
            let stage=try StagePaths.root().deletingLastPathComponent().resolvingSymlinksInPath().standardizedFileURL.path
            guard !url.resolvingSymlinksInPath().standardizedFileURL.path.hasPrefix(stage+"/") else{throw StyleProfileIssue("Choose a destination outside the rehearsal folder.")}
            try data.write(to:url,options:.atomic);return true
        }
        private func execute(_ action:String,_ body:[String:Any]) throws -> Any {
            guard let profile = owner.profiles.snapshot, let looks = owner.book.state else { throw StyleProfileIssue("Reopen the shared profile and try again.") }
            func change(_ image:(UUID,Data)? = nil, _ edit:(inout LooksData)throws -> Void) throws {
                guard (body["rev"] as? String) == looks.revision.uuidString else { throw StyleProfileIssue("The notebook changed. Review the latest version and try again.") }
                guard owner.book.change(image:image,edit) else { throw StyleProfileIssue(owner.book.message ?? "The notebook is busy. Try again.") }
            }
            func save(_ next:StyleProfile) throws {
                guard (body["rev"] as? String) == (profile.revision?.uuidString ?? "") else { throw StyleProfileIssue("Your profile changed. Review the latest version and try again.") }
                try owner.profiles.save(next,replacing:profile.revision)
            }
            let notebook = looks.data.colourNotebook ?? ColourNotebook.initial()
            switch action {
            case "state":
                var state=try ColourViewState.state(profile, looks, dark:owner.scheme == .dark, glass:GlassDefaults.unit(owner.glass), solid:owner.reducedTransparency, reduceMotion:owner.reducedMotion || owner.motion <= 0, seasonal:owner.seasonal,wardrobe:owner.wardrobe,stylist:owner.stylist || owner.radar || owner.lifestyle)
                if owner.lifestyle || owner.stylist {
                    if let draft=owner.wardrobeDraft {state["wardrobeDraft"]=try JSONSerialization.jsonObject(with:JSONEncoder().encode(draft))}
                    state["calendarDay"]=owner.vm.today
                    state["scheduleActivities"]=owner.scheduleActivities
                    state["timetable"]=owner.vm.data.courses.filter{!$0.archived}.map{c in ["id":c.id,"name":c.name,"weekdays":c.schedule.map(\.weekday),"periods":c.schedule.map{["id":$0.id,"weekday":$0.weekday,"time":$0.time] as [String:Any]}] as [String:Any]}
                    if owner.lifestyle {
                        let date=SuiteDay.date(owner.vm.today)
                        state["routine8"]=looks.data.tasks.map{t in ["id":t.id.uuidString,"title":t.title,"period":t.period.rawValue,"linked":t.disciplineID != nil,"due":LooksDiscipline.due(t,suite:owner.suite,date:date),"done":LooksDiscipline.done(t,data:looks.data,suite:owner.suite,date:date)] as [String:Any]}
                        state["looksReminder"]=looks.data.reminderOn
                        state["wardrobeReminder"]=looks.data.wardrobeLedger?.remindersOn ?? false
                        state["supplies8"]=looks.data.supplies.map{["id":$0.id.uuidString,"name":$0.name,"kind":$0.kind.rawValue,"owned":$0.owned] as [String:Any]}
                    }
                }
                return state
            case "openAdvancedStylist":
                guard owner.wardrobe,!owner.stylist,let open=owner.openStylist else{throw StyleProfileIssue("Open the wardrobe builder first.")}
                let draft=try decode(WardrobeOutfit.self,body)
                let ids=Set(notebook.wardrobe.map(\.id))
                guard draft.pieces.count<=24,draft.name.count<=150,draft.notes.count<=2000,
                      WardrobeRules.unique(draft.pieces.map(\.item)),draft.pieces.allSatisfy({ids.contains($0.item)&&WardrobeRules.slots.contains($0.slot)}) else{throw StyleProfileIssue("Review the garments in this draft.")}
                open(draft)
            case "shopInit":
                guard owner.lifestyle else{throw StyleProfileIssue("Open Shopping & calendar.")}
                if looks.data.lifestylePlanner==nil, !owner.book.change({d in d.lifestylePlanner=LifestyleBook.initial(d)}){throw StyleProfileIssue("Could not open the local planner.")}
            case "shopSave":
                guard owner.lifestyle else{throw StyleProfileIssue("Open Shopping & calendar.")}
                let next=try decode(LifestyleBook.self,body)
                var photo:(UUID,Data)?
                if let s=body["jpeg"] as? String, let str=body["photo"] as? String,let id=UUID(uuidString:str),let data=Data(base64Encoded:s),WardrobeMedia.jpeg(data,700_000){photo=(id,data)}
                try change(photo){try LifestyleBook.save(next,to:&$0)}
            case "shopPurchase","shopCorrection":
                guard owner.lifestyle else{throw StyleProfileIssue("Open Shopping & calendar.")}
                let p=try decode(PurchaseInput.self,body)
                if action=="shopCorrection" {try change{try LifestyleBook.record(p,correction:true,data:&$0)}}
                else {
                    guard let expected=(body["rev"] as? String).flatMap(UUID.init(uuidString:)) else{throw StyleProfileIssue("Reopen the shopping item.")}
                    try owner.book.shoppingPurchase(p,expected:expected,thumbnail:(body["thumbnail"] as? String).flatMap{Data(base64Encoded:$0)})
                }
            case "shopGroom":
                guard owner.lifestyle else{throw StyleProfileIssue("Open Shopping & calendar.")}
                let p=try decode(GroomingProduct.self,body);try change{try LifestyleBook.storeProduct(p,data:&$0)}
            case "shopPhoto":
                guard owner.lifestyle,let id=(body["id"] as? String).flatMap(UUID.init(uuidString:)) else{return ""}
                return try owner.book.shoppingPhoto(id).base64EncodedString()
            case "shopOpen":
                guard owner.lifestyle,let raw=body["url"] as? String,FashionRadar.link(raw),let url=URL(string:raw) else{throw StyleProfileIssue("Enter a public HTTPS product or shop link.")}
                return NSWorkspace.shared.open(url)
            case "shopExport":
                guard owner.lifestyle,let t=body["text"] as? String,t.utf8.count<=1_500_000 else{throw StyleProfileIssue("Choose a smaller report.")}
                if body["format"] as? String=="PDF"{return try exportAsset(LifestyleServices.pdf(t),mime:"application/pdf",name:"STYLE X wardrobe report")}
                return try exportAsset(Data(t.utf8),mime:"text/csv",name:"STYLE X wardrobe report")
            case "shopRoutine":
                guard owner.lifestyle,!looks.data.paused,let id=(body["id"] as? String).flatMap(UUID.init(uuidString:)),let task=looks.data.tasks.first(where:{$0.id==id}),let done=body["done"] as? Bool else{throw StyleProfileIssue("Choose an active LOOKS X routine.")}
                let date=SuiteDay.date(owner.vm.today)
                if let key=task.disciplineID {
                    guard owner.suite.ready,owner.suite.change({try $0.setLooksCompletion(id:key,day:SuiteDay.key(date),done:done)}) else{throw StyleProfileIssue("Discipline task is unavailable.")}
                }else{try change{try $0.setDone(task,date:date,done:done)}}
            case "radarInit":
                guard owner.radar else {throw StyleProfileIssue("Open Fashion Radar.")}
                if looks.data.fashionRadar==nil, !owner.book.change({$0.fashionRadar=FashionRadar.initial()}) {throw StyleProfileIssue("Could not initialize Radar.")}
            case "radarCancel":
                guard owner.radar else {throw StyleProfileIssue("Open Fashion Radar.")};radarTask?.cancel()
            case "radarConfirmRemove":
                guard owner.radar else{return false}
                return confirm("Remove moodboard reference?","Remove this reference and its saved board photo?",action:"Remove")
            case "radarRecheck":
                guard owner.radar,let id=(body["id"] as? String).flatMap(UUID.init(uuidString:)) else {throw StyleProfileIssue("Choose a source.")}
                if confirm("Recheck original source?","Confirm that you have opened the source and verified that it still supports this observation.",action:"Mark verified") {
                    try change {try $0.fashionRadar?.recheck(id)}
                }
            case "radarReview":
                guard owner.radar,looks.data.fashionRadar != nil else {throw StyleProfileIssue("Open Fashion Radar.")}
                let trend=try decode(FashionTrend.self,body)
                try change {try $0.fashionRadar?.review(trend)}
            case "radarSave":
                guard owner.radar,let r=looks.data.fashionRadar else {throw StyleProfileIssue("Open Fashion Radar.")}
                let j=try decode(RadarJournal.self,body)
                try r.checkNewGarments(j,wardrobe:notebook.wardrobe)
                var image:(UUID,Data)?
                if let raw=body["jpeg"] as? String,let s=body["photo"] as? String,let id=UUID(uuidString:s),
                   let data=Data(base64Encoded:raw),WardrobeMedia.jpeg(data,700_000){image=(id,data)}
                try change(image){$0.fashionRadar?.journal=j;$0.fashionRadar?.enqueueAlerts([])}
                if j.preferences.notifications=="Off" {
                    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers:["fashionradar.digest"])
                    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers:["fashionradar.digest"])
                }
            case "radarDigest":
                guard owner.radar,var r=looks.data.fashionRadar, r.journal.preferences.notifications != "Off",
                      let labels=body["labels"] as? [String],Set(labels).isSubset(of:r.journal.preferences.categories) else{return false}
                r.enqueueAlerts(labels)
                if r.pendingAlerts != looks.data.fashionRadar?.pendingAlerts {
                    guard owner.book.change({$0.fashionRadar?.enqueueAlerts(labels)}) else{return false}
                }
                guard !digestSending,r.digestDue(),let pending=r.pendingAlerts else{return false}
                digestSending=true
                let content=UNMutableNotificationContent();content.title="Fashion Radar X";content.body=pending.joined(separator:" · ")
                let request=UNNotificationRequest(identifier:"fashionradar.digest",content:content,trigger:nil)
                UNUserNotificationCenter.current().add(request){err in
                    Task {@MainActor in
                        self.digestSending=false
                        if err==nil { _=self.owner.book.change{d in
                            guard var radar=d.fashionRadar else{return}
                            radar.lastNotification=FashionRadar.stamp()
                            radar.pendingAlerts=(radar.pendingAlerts ?? []).filter{!pending.contains($0)}
                            d.fashionRadar=radar
                        }}
                    }
                }
            case "radarPhoto":
                guard owner.radar,let s=body["id"] as? String,let id=UUID(uuidString:s) else {throw StyleProfileIssue("Choose a moodboard image.")}
                return try owner.book.radarPhoto(id).base64EncodedString()
            case "radarSource":
                guard owner.radar,let s=body["url"] as? String,FashionRadar.link(s),let url=URL(string:s),let r=looks.data.fashionRadar,
                      r.trends.contains(where:{$0.evidence.contains(where:{$0.url==s})}) || r.inbox.contains(where:{$0.url==s}) else{return false}
                return NSWorkspace.shared.open(url)
            case "radarExport":
                guard owner.radar,let s=body["html"] as? String,s.utf8.count<=25_000_000 else {throw StyleProfileIssue("Choose a smaller board for export.")}
                return try exportAsset(Data(s.utf8),mime:"text/html",name:"Fashion moodboard")
            case "stylistSave":
                guard owner.stylist else{throw StyleProfileIssue("Open the personal stylist.")}
                let next=try decode(StylistBook.self,body)
                try next.validateNewReferences(replacing:looks.data.stylistBook,wardrobe:notebook.wardrobe)
                var photo:(UUID,Data)?
                if let id=next.study?.photo, id != looks.data.stylistBook?.study?.photo {
                    guard let raw=body["jpeg"] as? String,let data=Data(base64Encoded:raw),WardrobeMedia.jpeg(data,700_000) else{throw StyleProfileIssue("Invalid study photo.")}
                    photo=(id,data)
                }
                try change(photo){$0.stylistBook=next}
            case "stylistStudyImage":
                guard owner.stylist,let id=looks.data.stylistBook?.study?.photo else{return ""}
                return try owner.book.stylistStudyImage(id).base64EncodedString()
            case "stylistRoutine":
                guard owner.stylist,let name=body["name"] as? String,WardrobeRules.text(name,140) else{throw StyleProfileIssue("Enter a routine title.")}
                try change {try $0.addStylistWeekly(name)}
            case "wardrobeImage","wardrobeOriginal":
                guard owner.wardrobe,let key=body["id"] as? String,let id=UUID(uuidString:key),
                      let size=WardrobeImageSize(rawValue:body["size"] as? String ?? "thumbnail") else{throw StyleProfileIssue("Invalid photo selection.")}
                let asset=try owner.book.wardrobePhoto(id,size:size)
                if action=="wardrobeOriginal" {return try exportAsset(asset.data,mime:asset.mime,name:"Garment original")}
                return ["data":asset.data.base64EncodedString(),"mime":asset.mime,"kept":asset.kept]
            case "wardrobeCollage":
                guard owner.wardrobe,let raw=body["data"] as? String,let data=Data(base64Encoded:raw),WardrobeMedia.jpeg(data,3_000_000) else {throw StyleProfileIssue("Invalid collage.")}
                return try exportAsset(data,mime:"image/jpeg",name:"Wardrobe outfit")
            case "wardrobeNotifications":owner.book.requestWardrobeReminders()
            case "saveSeasonal":
                let next=try decode(SeasonalSettings.self,body)
                try next.validate()
                try change { $0.seasonalSettings=next }
            case "tailorPreview","tailorSave","tailorPrint":
                let card=try decode(SeasonalTailorRequest.self,body).card(profile:profile.profile)
                guard body["profileRev"] as? String == (profile.revision?.uuidString ?? "") else {throw StyleProfileIssue("The shared profile changed. Review the fitting card again.")}
                if action=="tailorSave", !looks.data.cards.contains(where: { $0.text == card.text }) {try change { $0.cards.append(card) }}
                if action=="tailorPrint" {TailorStudio.printCard(card)}
                return card.text
            case "saveProfile": try save(try decode(ColourProfileEdit.self,body).applying(to:profile.profile))
            case "editIdentity": owner.vm.editor = .style(profile,restored:nil)
            case "profileExport": StyleDashboard.export(profile,vm:owner.vm)
            case "profileRestore": StyleDashboard.reviewBackup(profile,vm:owner.vm)
            case "bookExport", "bookRestore": owner.book.backup(restore:action == "bookRestore")
            case "saveNotebook":
                let next = try decode(ColourNotebook.self,body)
                guard next.photoID == notebook.photoID else { throw StyleProfileIssue("Use the portrait controls to change a saved photo.") }
                try next.validate()
                try change { $0.colourNotebook = next }
            case "pick":
                guard let image = try LocalLookImage.pick() else { return "" }
                if body["purpose"] as? String == "drape" { portrait = image }
                return image.base64EncodedString()
            case "readPhoto":
                guard let id = notebook.photoID else { return "" }
                return try owner.book.colourPhoto(id).base64EncodedString()
            case "savePhoto":
                guard let bytes = portrait else { throw StyleProfileIssue("Import a draping portrait first.") }
                let id = UUID()
                var next = notebook
                next.photoID = id
                try change((id,bytes)) { $0.colourNotebook = next }
                portrait = nil
            case "forgetPreview": portrait = nil
            case "erasePhoto":
                var next = notebook
                next.photoID = nil
                try change { $0.colourNotebook = next }
                portrait = nil
            case "eraseNotebook":
                if confirm("Delete colour notebook?", "Delete the colour notebook, all shared owned garments, their photos and the draping portrait? Historical outfit and wear references keep the garment name.", action:"Delete") {
                    try change { $0.colourNotebook = nil }; portrait = nil
                }
            case "eraseTraits":
                if confirm("Clear colour profile?", "Clear complexion, natural tone, undertone, hair and eye observations and colour analysis from the shared profile?", action:"Clear") {
                    var next = profile.profile
                    next.colourTraits = nil; next.skinTone = ""; next.complexion = ""; next.undertone = ""
                    try save(next)
                }
            case "glass":
                guard let n = body["value"] as? Double, n.isFinite else { throw StyleProfileIssue("Invalid glass intensity.") }
                owner.glass = GlassDefaults.unit(n)
            default: throw StyleProfileIssue("Unknown colour workspace action.")
            }
            return true
        }
    }
}
