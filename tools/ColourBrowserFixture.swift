// Test transport for the shipped colour workspace. Run only against a temporary fixture directory.
import Foundation

@main struct ColourBrowserFixture {
    static func main() throws {
        let root = URL(fileURLWithPath:CommandLine.arguments[1])
        let request = try JSONSerialization.jsonObject(with:FileHandle.standardInput.readDataToEndOfFile()) as! [String:Any]
        let action = request["action"] as! String
        let profile = StyleProfileFile(root:root), p = try profile.load()
        let db = try LooksStore(url:root.appendingPathComponent(LooksStore.filename)), b = try db.load()
        func rev() throws -> UUID {
            guard let rev = (request["rev"] as? String).flatMap(UUID.init(uuidString:)) else { throw StyleProfileIssue("Missing test revision.") }
            return rev
        }
        func value<T:Decodable>(_ t:T.Type) throws -> T {
            try JSONDecoder().decode(t,from:JSONSerialization.data(withJSONObject:request["value"]!))
        }
        var result: Any = true
        var n = b.data.colourNotebook ?? ColourNotebook.initial()
        switch action {
        case "shopState","radarState","state","seasonalState","wardrobeState","stylistState":
            result = try ColourViewState.state(p,b,dark:false,glass:0.68,solid:false,reduceMotion:false,seasonal:action=="seasonalState",wardrobe:["shopState","radarState","wardrobeState","stylistState"].contains(action),stylist:["shopState","radarState","stylistState"].contains(action))
        case "shopInit":
            if b.data.lifestylePlanner==nil {_=try db.change(b.revision){d in d.lifestylePlanner=LifestyleBook.initial(d)}}
        case "shopSave":
            let next=try value(LifestyleBook.self)
            let image=(request["photo"] as? String).flatMap(UUID.init(uuidString:)).flatMap{id in (request["jpeg"] as? String).flatMap{Data(base64Encoded:$0)}.map{(id,$0)}}
            _=try db.change(rev(),image:image){try LifestyleBook.save(next,to:&$0)}
        case "shopPurchase","shopCorrection":
            let p=try value(PurchaseInput.self)
            if action=="shopCorrection" {_=try db.change(rev()){try LifestyleBook.record(p,correction:true,data:&$0)}}
            else {_=try db.shoppingPurchase(p,expected:rev(),thumbnail:(request["thumbnail"] as? String).flatMap{Data(base64Encoded:$0)})}
        case "shopGroom":
            let p=try value(GroomingProduct.self);_=try db.change(rev()){try LifestyleBook.storeProduct(p,data:&$0)}
        case "shopPhoto":
            let id=UUID(uuidString:request["id"] as! String)!;guard b.data.lifestylePlanner?.photos.contains(id)==true else{throw StyleProfileIssue("Unknown image.")};result=try db.photo(id).base64EncodedString()
        case "shopExport":
            try (request["text"] as! String).write(to:root.appendingPathComponent("report.txt"),atomically:true,encoding:.utf8)
        case "radarInit":
            if b.data.fashionRadar==nil {_=try db.change(b.revision){$0.fashionRadar=FashionRadar.initial()}}
        case "radarSave":
            let j=try value(RadarJournal.self);try b.data.fashionRadar?.checkNewGarments(j,wardrobe:n.wardrobe)
            let img=(request["photo"] as? String).flatMap(UUID.init(uuidString:)).flatMap{id in (request["jpeg"] as? String).flatMap{Data(base64Encoded:$0)}.map{(id,$0)}}
            _=try db.change(rev(),image:img){$0.fashionRadar?.journal=j}
        case "radarPhoto":
            guard let id=(request["id"] as? String).flatMap(UUID.init(uuidString:)),b.data.fashionRadar?.photoIDs.contains(id)==true else {throw StyleProfileIssue("Unknown moodboard image.")}
            result=try db.photo(id).base64EncodedString()
        case "radarConfirmRemove": result=true
        case "radarRecheck":
            let id=UUID(uuidString:request["id"] as! String)!
            _=try db.change(rev()){try $0.fashionRadar?.recheck(id)}
        case "radarReview":
            let t=try value(FashionTrend.self);_=try db.change(rev()){try $0.fashionRadar?.review(t)}
        case "radarExport":
            try (request["html"] as! String).write(to:root.appendingPathComponent("board.html"),atomically:true,encoding:.utf8)
        case "stylistSave":
            let next=try value(StylistBook.self)
            try next.validateNewReferences(replacing:b.data.stylistBook,wardrobe:n.wardrobe)
            let image=next.study.flatMap { s in (request["jpeg"] as? String).flatMap{Data(base64Encoded:$0)}.map{(s.photo,$0)} }
            _=try db.change(rev(),image:image){$0.stylistBook=next}
        case "stylistRoutine":
            _=try db.change(rev()){try $0.addStylistWeekly(request["name"] as? String ?? "")}
        case "stylistStudyImage":
            result=try b.data.stylistBook?.study.map{try db.photo($0.photo).base64EncodedString()} ?? ""
        case "wardrobeCommand":
            let cmd=try value(WardrobeCommand.self)
            let media=try JSONDecoder().decode([WardrobeMedia].self,from:JSONSerialization.data(withJSONObject:request["media"] ?? []))
            _=try db.change(rev(),wardrobeMedia:media,wardrobeCopies:cmd.copies ?? []){try WardrobeRules.apply(cmd,to:&$0)}
        case "wardrobeImage":
            let asset=try db.wardrobeImage(UUID(uuidString:request["id"] as! String)!,size:WardrobeImageSize(rawValue:request["size"] as? String ?? "thumbnail")!)
            result=["data":asset.data.base64EncodedString(),"mime":asset.mime,"kept":asset.kept]
        case "wardrobeCollage":
            let d=Data(base64Encoded:request["data"] as! String)!
            guard WardrobeMedia.jpeg(d,3_000_000) else{throw StyleProfileIssue("Invalid collage.")}
            try d.write(to:root.appendingPathComponent("collage.jpg"))
        case "saveProfile":
            guard (request["rev"] as? String) == (p.revision?.uuidString ?? "") else { throw StyleProfileIssue("Test revision mismatch.") }
            try _ = profile.save(value(ColourProfileEdit.self).applying(to:p.profile),replacing:p.revision)
        case "saveNotebook":
            let next = try value(ColourNotebook.self)
            guard next.photoID == n.photoID else { throw StyleProfileIssue("Photo link mismatch.") }
            _ = try db.change(rev()){ $0.colourNotebook = next }
        case "saveSeasonal":
            let next=try value(SeasonalSettings.self); _ = try db.change(rev()){$0.seasonalSettings=next}
        case "tailorPreview","tailorSave":
            let card=try value(SeasonalTailorRequest.self).card(profile:p.profile)
            if action=="tailorSave", !b.data.cards.contains(where: { $0.text == card.text }) {_ = try db.change(rev()){$0.cards.append(card)}}
            result=card.text
        case "pick": result = try Data(contentsOf:root.appendingPathComponent("input.jpg")).base64EncodedString()
        case "savePhoto":
            let id = UUID(); n.photoID = id
            _ = try db.change(rev(),image:(id,Data(contentsOf:root.appendingPathComponent("input.jpg")))){ $0.colourNotebook = n }
        case "readPhoto": if let id = n.photoID { result = try db.photo(id).base64EncodedString() } else { result = "" }
        case "erasePhoto": n.photoID = nil; _ = try db.change(rev()){ $0.colourNotebook = n }
        default: throw StyleProfileIssue("Unsupported fixture action.")
        }
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject:result,options:.fragmentsAllowed))
    }
}
