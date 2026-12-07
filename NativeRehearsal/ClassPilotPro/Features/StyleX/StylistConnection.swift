import AppKit
import Security
import WebKit

enum StylistSecrets {
    private static func query(_ endpoint:String)->[String:Any] {
        [kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"LIFE X · Stylist provider",kSecAttrAccount as String:endpoint]
    }
    static func get(_ endpoint:String)throws->String{
        var q=query(endpoint);q[kSecReturnData as String]=true;q[kSecMatchLimit as String]=kSecMatchLimitOne
        var item:CFTypeRef?;let code=SecItemCopyMatching(q as CFDictionary,&item)
        if code==errSecItemNotFound{return ""}
        guard code==errSecSuccess,let d=item as? Data,let s=String(data:d,encoding:.utf8) else{throw StyleProfileIssue("Keychain could not read this credential.")};return s
    }
    static func set(_ secret:String,endpoint:String)throws{
        let q=query(endpoint)
        if secret.isEmpty{let s=SecItemDelete(q as CFDictionary);guard s==errSecSuccess || s==errSecItemNotFound else{throw StyleProfileIssue("Keychain could not remove this credential.")};return}
        let fields=[kSecValueData as String:Data(secret.utf8)]
        let code=SecItemUpdate(q as CFDictionary,fields as CFDictionary)
        if code==errSecItemNotFound {
            var add=q.merging(fields){_,b in b};add[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            guard SecItemAdd(add as CFDictionary,nil)==errSecSuccess else{throw StyleProfileIssue("Keychain could not store this credential.")}
        }else if code != errSecSuccess{throw StyleProfileIssue("Keychain could not update this credential.")}
    }
}
@MainActor enum StylistConnection {
    static let defaults=UserDefaults.standard
    static let configKey="lifex.stylist.connection.v1"
    static var config:[String:Any]{defaults.dictionary(forKey:configKey) ?? ["base":"","model":"","stream":false,"tested":false,"enabled":false]}
    static func confirm(_ title:String,_ message:String,_ action:String)->Bool {
        let a=NSAlert();a.messageText=title;a.informativeText=message;a.addButton(withTitle:action);a.addButton(withTitle:"Cancel");return a.runModal() == .alertFirstButtonReturn
    }
    static func approvePayload(_ data:String,destination:String,testing:Bool)->Bool{
        let a=NSAlert();a.messageText=testing ? "Send a synthetic connection test?" : "Send these outfit details?"
        a.informativeText=destination+"\nReview the complete shortlist to be shared."
        let scroll=NSScrollView(frame:NSRect(x:0,y:0,width:450,height:170));scroll.hasVerticalScroller=true
        let view=NSTextView(frame:scroll.contentView.bounds);view.isEditable=false;view.isSelectable=true;view.isVerticallyResizable=true
        view.autoresizingMask=[.width];view.textContainer?.widthTracksTextView=true;view.string=data
        scroll.documentView=view;a.accessoryView=scroll;a.addButton(withTitle:"Send once");a.addButton(withTitle:"Cancel")
        return a.runModal() == .alertFirstButtonReturn
    }
    static func configure()throws{
        let c=config,a=NSAlert();a.messageText="Configure compatible chat completions";a.informativeText="Use a provider API base ending in /v1 when required. A blank credential keeps the key for this exact base. Local endpoints can run without a key."
        let base=NSTextField(string:c["base"] as? String ?? ""),model=NSTextField(string:c["model"] as? String ?? ""),key=NSSecureTextField(),stream=NSButton(checkboxWithTitle:"Use streamed responses (SSE)",target:nil,action:nil)
        base.placeholderString="https://host/v1 or http://127.0.0.1:port/v1";model.placeholderString="Model identifier";key.placeholderString="Optional API key";stream.state=(c["stream"] as? Bool)==true ? .on:.off
        let inputRate=NSTextField(string:c["inputRate"] as? String ?? ""),outputRate=NSTextField(string:c["outputRate"] as? String ?? "")
        inputRate.placeholderString="Optional input USD per million tokens";outputRate.placeholderString="Optional output USD per million tokens"
        let stack=NSStackView(views:[NSTextField(labelWithString:"API base"),base,NSTextField(labelWithString:"Model"),model,NSTextField(labelWithString:"Keychain credential"),key,stream,inputRate,outputRate]);stack.orientation = .vertical;stack.alignment = .leading;stack.spacing=5;stack.frame=NSRect(x:0,y:0,width:430,height:252)
        for f in [base,model,key,inputRate,outputRate]{f.widthAnchor.constraint(equalToConstant:420).isActive=true}
        a.accessoryView=stack;a.addButton(withTitle:"Save configuration");a.addButton(withTitle:"Cancel");guard a.runModal() == .alertFirstButtonReturn else{return}
        let b=base.stringValue.trimmingCharacters(in:.whitespacesAndNewlines),m=model.stringValue.trimmingCharacters(in:.whitespacesAndNewlines)
        _=try CompatibleStylistProvider(endpoint:b,model:m,stream:stream.state == .on)
        for field in [inputRate,outputRate] where !field.stringValue.isEmpty {
            guard let n=Double(field.stringValue),n.isFinite,(0...100000).contains(n) else{throw StyleProfileIssue("Enter a valid optional USD token rate.")}
        }
        if !key.stringValue.isEmpty{try StylistSecrets.set(key.stringValue,endpoint:b)}
        defaults.set(["inputRate":inputRate.stringValue,"outputRate":outputRate.stringValue,"base":b,"model":m,"stream":stream.state == .on,"enabled":false,"tested":false],forKey:configKey)
    }
    static func handle(_ action:String,_ body:[String:Any],web:WKWebView?)async throws ->Any{
        var c=config
        switch action{
        case "providerStatus":return c
        case "providerConfigure":try configure();return config
        case "providerForget":
            if confirm("Remove provider configuration?","The current endpoint credential will be removed from Keychain.","Remove"){try StylistSecrets.set("",endpoint:c["base"] as? String ?? "");defaults.removeObject(forKey:configKey)};return config
        case "providerOff":c["enabled"]=false;defaults.set(c,forKey:configKey);return c
        case "providerOn":guard c["tested"] as? Bool==true else{throw StyleProfileIssue("Test this endpoint and model first.")};c["enabled"]=true;defaults.set(c,forKey:configKey);return c
        default:break
        }
        let testing=action=="providerTest",b=c["base"] as? String ?? "",m=c["model"] as? String ?? ""
        guard testing || (action=="providerRank" && c["enabled"] as? Bool==true && c["tested"] as? Bool==true) else{throw StyleProfileIssue("Offline-only mode is active.")}
        let adapter=try CompatibleStylistProvider(endpoint:b,model:m,stream:c["stream"] as? Bool ?? false)
        let choices:[StylistCandidate]
        if testing {choices=[StylistCandidate(id:UUID(),slots:["Trousers"],palette:["#FFFFFF"],factors:Dictionary(uniqueKeysWithValues:StylistBook.keys.map{($0,50)}),style:"Test",occasion:"Test")]}
        else{choices=try JSONDecoder().decode([StylistCandidate].self,from:JSONSerialization.data(withJSONObject:body["choices"] ?? []))}
        let share=String(decoding:try JSONEncoder().encode(choices),as:UTF8.self)
        guard approvePayload(share,destination:b+" · "+m,testing:testing) else{throw StyleProfileIssue("Request cancelled. Local recommendations are available.")}
        let secret=try StylistSecrets.get(b)
        if testing {c["tested"]=false;c["enabled"]=false;defaults.set(c,forKey:configKey)}
        let result=try await adapter.rank(choices,key:secret){bytes in DispatchQueue.main.async {web?.evaluateJavaScript("window.stylistProgress?.("+String(bytes)+")",completionHandler:nil)}}
        if testing {guard config["base"] as? String==b,config["model"] as? String==m else{throw StyleProfileIssue("Configuration changed. Test again.")};c["tested"]=true;defaults.set(c,forKey:configKey)}
        var reply:[String:Any]=["choice":result.vote.choice.uuidString,"factor":result.vote.factor,"tested":true]
        if let n=result.input{reply["input"]=n};if let n=result.output{reply["output"]=n};return reply
    }
}
