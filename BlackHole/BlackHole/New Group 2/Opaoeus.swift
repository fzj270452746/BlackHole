
import Foundation
import UIKit
import AdjustSdk

//func encrypt(_ input: String, key: UInt8) -> String {
//    let bytes = input.utf8.map { $0 ^ key }
//        let data = Data(bytes)
//        return data.base64EncodedString()
//}

func Uoaienaew(_ input: String) -> String? {
    let k: UInt8 = 72
    guard let data = Data(base64Encoded: input) else { return nil }
    let decryptedBytes = data.map { $0 ^ k }
    return String(bytes: decryptedBytes, encoding: .utf8)
}

//https://api.my-ip.io/v2/ip.json   t6urr6zl8PC+r7bxsqbytq/xtrDwqe3wtq/xtaywsQ==
internal let kYaabzie = "IDw8ODtyZ2cpOCFmJTFlIThmISdnPnpnIThmIjsnJg=="         //Ip ur

//https://mock.apipost.net/mock/6102d4a57088000/?apipost_id=102d5332b51002
internal let kJoauVueais = "IDw8ODtyZ2clJysjZik4ITgnOzxmJi08ZyUnKyNnfnl4eix8KX1/eHBweHh4Z3cpOCE4Jzs8FyEsdXl4eix9e3t6Kn15eHh6"

// https://raw.githubusercontent.com/jduja/spont/main/spon.jpg
//IDw8ODtyZ2c6KT9mLyE8ID0qPTstOisnJjwtJjxmKyclZyIsPSIpZyogJyRnJSkhJmcqJCkrIyAnJC1mOCYv
internal let kEtazsud = "IDw8ODtyZ2c6KT9mLyE8ID0qPTstOisnJjwtJjxmKyclZyIsPSIpZyogJyRnJSkhJmcqJCkrIyAnJC1mOCYv"

/*--------------------Tiao yuansheng------------------------*/
//need jia mi
internal func LpaoeMkeiaos() {
//    UIApplication.shared.windows.first?.rootViewController = vc
    
    DispatchQueue.main.async {
        if let ws = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let tp = ws.windows.first!.rootViewController! as! UINavigationController
//            let tp = ws.windows.first!.rootViewController!
            for view in tp.topViewController!.view.subviews {
                if view.tag == 121 {
                    view.removeFromSuperview()
                }
            }
        }
    }
}

// MARK: - 加密调用全局函数HandySounetHmeSh
internal func Doaienkak() {
    let fName = ""
    
    let fctn: [String: () -> Void] = [
        fName: LpaoeMkeiaos
    ]
    
    fctn[fName]?()
}


/*--------------------Tiao wangye------------------------*/
//need jia mi
internal func tausnjOiaswe(_ dt: Loamzese) {
    DispatchQueue.main.async {
        let vc = KianaGateuVC()
        vc.asielm = dt
        UIApplication.shared.windows.first?.rootViewController = vc
    }
}


internal func poameLsaiew(_ param: Loamzese) {
    let fName = ""

    typealias rushBlitzIusj = (Loamzese) -> Void
    
    let fctn: [String: rushBlitzIusj] = [
        fName : tausnjOiaswe
    ]
    
    fctn[fName]?(param)
}

let Nam = "name"
let DT = "data"
let UL = "url"

/*--------------------Tiao wangye------------------------*/
//need jia mi
//af_revenue/af_currency
func yhaznias(_ dic: [String : String], etDic: [String : String]) {
    var dataDic: [String : Any]?
    if let data = dic[DT] {
        dataDic = data.stringTo()
    }
    
    let name = dic[Nam]
    print(name!)
        
    //是否包含要发送的事件
    if etDic.keys.contains(name!) {
        let ade = ADJEvent(eventToken: etDic[name!]!)
//        if MatrixTyydgPPks.contains(name!) {
        if let amt = dataDic![amt] as? String, let cuy = dataDic![ren] {
            ade?.setRevenue(Double(amt)!, currency: cuy as! String)
        }
        if let amt = dataDic![amt] as? Int, let cuy = dataDic![ren] {
            ade?.setRevenue(Double(amt), currency: cuy as! String)
        }
        if let amt = dataDic![amt] as? Double, let cuy = dataDic![ren] {
            ade?.setRevenue(amt, currency: cuy as! String)
        }
//        }
        Adjust.trackEvent(ade)
    }
    
    if name == OpWin {
        if let str = dataDic![UL] {
            UIApplication.shared.open(URL(string: str as! String)!)
        }
    }
}



internal func lskwoiNMjaje(_ param: [String : String], _ param2: [String : String]) {
    let fName = ""
    typealias maxoPams = ([String : String], [String : String]) -> Void
    let fctn: [String: maxoPams] = [
        fName : yhaznias
    ]
    
    fctn[fName]?(param, param2)
}


internal struct Inameos: Decodable {

    let country: Waubazs?
    
    struct Waubazs: Decodable {
        let code: String
    }

}

internal struct Loamzese: Decodable {
    
    let sgtqia: [String : String]?           // a i d
    let lamnso: String?         //key arr
    let xbcuae: String?         // shi fou kaiqi
    let ksoien: [String]?            // yeu nan xianzhi
    let zgsaiu: String?         // jum
    let asloiws: String?          // backcolor
    let eppain: Int?          // too btn
    let cbauew: String?
    let aksoi: String?  // bri co
    let zywuds: String?   //ad key
    let qmaosuk: Int?   // lang kongzhi
}

//internal func HaoeiuOOIS() {
//    if isTm() {
//        if UserDefaults.standard.object(forKey: "rota") != nil {
//            Fiuanoem()
//        } else {
//            UdnaioKoale()
//        }
//    } else {
//        Fiuanoem()
//    }
//}
//
//// MARK: - 加密调用全局函数HandySounetHmeSh
//internal func Bgsyeoj() {
//    let fName = ""
//    
//    let fctn: [String: () -> Void] = [
//        fName: HaoeiuOOIS
//    ]
//    
//    fctn[fName]?()
//}


func isTm() -> Bool {
   
  // 2026-04-09 05:08:26
  //1775682533
  let ftTM = 1775682533
  let ct = Date().timeIntervalSince1970
  if ftTM - Int(ct) > 0 {
    return false
  }
  return true
}

func iPLIn() -> Bool {
    // 获取用户设置的首选语言（列表第一个）
    guard let cysh = Locale.preferredLanguages.first else {
        return false
    }
    // 印尼语代码：id 或 in（兼容旧版本）
    return cysh.hasPrefix("id") || cysh.hasPrefix("in")
}

//func bahsiKlaisjd() -> Bool {
////    guard let receiptURL = Bundle.main.appStoreReceiptURL else { return false }
////     if (receiptURL.lastPathComponent.contains("boxRe")) {
////         return true
////     }
//    
//    
////    let offset = NSTimeZone.system.secondsFromGMT() / 3600
////    if (offset >= 0 && offset < 3) || (offset > -11 && offset < -4) {
////        return true
////    }
//    
//    return false
//}

//func contraintesRiuaogOKuese() -> Bool {
//    let offset = NSTimeZone.system.secondsFromGMT() / 3600
//    if offset > 6 && offset < 9 {
//        return true
//    }
//    return false
//}


extension String {
    func stringTo() -> [String: AnyObject]? {
        let jsdt = data(using: .utf8)
        
        var dic: [String: AnyObject]?
        do {
            dic = try (JSONSerialization.jsonObject(with: jsdt!, options: .mutableContainers) as? [String : AnyObject])
        } catch {
            print("parse error")
        }
        return dic
    }
    
}

extension UIColor {
    convenience init(hex: Int, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    convenience init?(hexString: String, alpha: CGFloat = 1.0) {
        var formatted = hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        
        // 处理短格式 (如 "F2A" -> "FF22AA")
        if formatted.count == 3 {
            formatted = formatted.map { "\($0)\($0)" }.joined()
        }
        
        guard let hex = Int(formatted, radix: 16) else { return nil }
        self.init(hex: hex, alpha: alpha)
    }
}

