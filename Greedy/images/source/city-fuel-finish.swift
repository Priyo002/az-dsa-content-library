import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Finish generated diagrams with the exact course palette, cream card,
// transparent corners, and the original (not redrawn) logo artwork.
let args = CommandLine.arguments
let source = args[1], logoPath = args[2], destination = args[3]
func load(_ path: String) -> CGImage {
    let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(s, 0, nil)!
}
let original = load(source)
let w = original.width, h = original.height
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let info = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
var pixels = [UInt8](repeating: 0, count: w*h*4)
pixels.withUnsafeMutableBytes { buf in
    let c = CGContext(data: buf.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: cs, bitmapInfo: info)!
    c.draw(original, in: CGRect(x: 0,y: 0,width: w,height: h))
}
let palette: [[Double]] = [[239,235,218],[255,255,255],[0,92,131],[40,25,14],[1,43,65]]
for y in 0..<h {
    for x in 0..<w {
        let k = (y*w+x)*4
        let a = Double(pixels[k+3])
        if a < 40 || x < 30 || x >= w-30 || y < 280 || y >= h-35 {
            pixels[k]=0; pixels[k+1]=0; pixels[k+2]=0; pixels[k+3]=0
            continue
        }
        let rgb = [Double(pixels[k])*255/a, Double(pixels[k+1])*255/a, Double(pixels[k+2])*255/a]
        var best = 0
        var bestDistance = Double.infinity
        for i in 0..<palette.count {
            var distance = 0.0
            for ch in 0..<3 {
                let delta = rgb[ch]-palette[i][ch]
                distance += delta*delta
            }
            if distance < bestDistance { bestDistance = distance; best = i }
        }
        var result = palette[best]
        // Keep antialiased transitions while making flat regions exact.
        if bestDistance > 400 {
            var error = bestDistance
            for i in 0..<palette.count {
                for j in (i+1)..<palette.count {
                    var dot = 0.0, norm = 0.0
                    for ch in 0..<3 {
                        let d = palette[j][ch]-palette[i][ch]
                        dot += (rgb[ch]-palette[i][ch])*d
                        norm += d*d
                    }
                    let t = max(0,min(1,dot/norm))
                    var mixed = [Double](repeating:0,count:3)
                    var e = 0.0
                    for ch in 0..<3 {
                        mixed[ch] = palette[i][ch]+t*(palette[j][ch]-palette[i][ch])
                        let delta = rgb[ch]-mixed[ch]
                        e += delta*delta
                    }
                    if e < error { error = e; result = mixed }
                }
            }
        }
        for ch in 0..<3 { pixels[k+ch] = UInt8(result[ch].rounded()) }
        pixels[k+3] = 255
    }
}
let provider = CGDataProvider(data: Data(pixels) as CFData)!
let clean = CGImage(width: w,height: h,bitsPerComponent: 8,bitsPerPixel: 32,bytesPerRow: w*4,space: cs,bitmapInfo: CGBitmapInfo(rawValue:info),provider: provider,decode:nil,shouldInterpolate:true,intent:.defaultIntent)!
let ctx = CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:cs,bitmapInfo:info)!
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->CGColor { CGColor(colorSpace:cs,components:[r/255,g/255,b/255,1])! }
let frame = CGPath(roundedRect:CGRect(x:12,y:12,width:w-24,height:h-24),cornerWidth:35,cornerHeight:35,transform:nil)
ctx.addPath(frame);ctx.setFillColor(color(239,235,218));ctx.fillPath()
ctx.draw(clean,in:CGRect(x:0,y:0,width:w,height:h))
ctx.addPath(frame);ctx.setStrokeColor(color(1,43,65));ctx.setLineWidth(2.5);ctx.strokePath()
ctx.interpolationQuality = .high
let logo = load(logoPath)
let logoWidth: CGFloat = 150
let logoHeight = logoWidth * CGFloat(logo.height) / CGFloat(logo.width)
ctx.draw(logo,in:CGRect(x:1220,y:CGFloat(h)-140-logoHeight,width:logoWidth,height:logoHeight))
let output = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath:destination) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dest,output,nil)
precondition(CGImageDestinationFinalize(dest))
print(destination)
