import AppKit
import ImageIO
import UniformTypeIdentifiers
let input = "/Users/priyabratadas/CodexQueue/queue/task_6/812357ef-9898-40fa-8814-61b2be15a80f.png"
let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: input) as CFURL,nil)!
let img = CGImageSourceCreateImageAtIndex(source,0,nil)!
let crop = img.cropping(to: CGRect(x:2145,y:230,width:265,height:280))!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath:"tmp/city-fuel/logo-reference-crop.png") as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dest,crop,nil)
precondition(CGImageDestinationFinalize(dest))
