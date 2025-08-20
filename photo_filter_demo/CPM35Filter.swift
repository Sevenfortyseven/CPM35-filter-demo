import UIKit
import CoreImage

// Pipe operator for functional composition
precedencegroup ForwardApplication {
  associativity: left
}

infix operator |>: ForwardApplication

func |> <T, U>(value: T, function: (T) -> U) -> U {
  return function(value)
}

class CPM35Filter {
  private let context = CIContext()
  
  func apply(to inputImage: UIImage) -> UIImage? {
    guard let cgImage = inputImage.cgImage else { return nil }
    let ciImage = CIImage(cgImage: cgImage)
    
    let processedImage = ciImage
      |> applyExposure
      |> applyToneCurve
      |> applyVibrance
      |> applyColorControls
      |> applyColorMatrix
      |> applyVignette
      |> applyFilmGrain
    
    guard let outputCG = context.createCGImage(processedImage, from: processedImage.extent) else { return nil }
    return UIImage(cgImage: outputCG, scale: inputImage.scale, orientation: inputImage.imageOrientation)
  }
  
  private func applyExposure(to image: CIImage) -> CIImage {
    guard let filter = CIFilter(name: "CIExposureAdjust") else { return image }
    filter.setValue(image, forKey: kCIInputImageKey)
    filter.setValue(-0.05, forKey: kCIInputEVKey)
    return filter.outputImage ?? image
  }
  
  private func applyToneCurve(to image: CIImage) -> CIImage {
    guard let filter = CIFilter(name: "CIToneCurve") else { return image }
    filter.setValue(image, forKey: kCIInputImageKey)
    filter.setValue(CIVector(x: 0.0, y: 0.05), forKey: "inputPoint0")
    filter.setValue(CIVector(x: 0.25, y: 0.20), forKey: "inputPoint1")
    filter.setValue(CIVector(x: 0.5, y: 0.55), forKey: "inputPoint2")
    filter.setValue(CIVector(x: 0.75, y: 0.85), forKey: "inputPoint3")
    filter.setValue(CIVector(x: 1.0, y: 1.0), forKey: "inputPoint4")
    return filter.outputImage ?? image
  }
  
  private func applyVibrance(to image: CIImage) -> CIImage {
    guard let filter = CIFilter(name: "CIVibrance") else { return image }
    filter.setValue(image, forKey: kCIInputImageKey)
    filter.setValue(0.1, forKey: "inputAmount")
    return filter.outputImage ?? image
  }
  
  private func applyColorControls(to image: CIImage) -> CIImage {
    guard let filter = CIFilter(name: "CIColorControls") else { return image }
    filter.setValue(image, forKey: kCIInputImageKey)
    filter.setValue(1.05, forKey: "inputSaturation")
    filter.setValue(0.95, forKey: "inputContrast")
    return filter.outputImage ?? image
  }
  
  private func applyColorMatrix(to image: CIImage) -> CIImage {
    guard let filter = CIFilter(name: "CIColorMatrix") else { return image }
    filter.setValue(image, forKey: kCIInputImageKey)
    filter.setValue(CIVector(x: 1.05, y: 0, z: 0, w: 0), forKey: "inputRVector")
    filter.setValue(CIVector(x: 0, y: 0.95, z: 0, w: 0), forKey: "inputGVector")
    filter.setValue(CIVector(x: 0, y: 0, z: 0.90, w: 0), forKey: "inputBVector")
    filter.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
    return filter.outputImage ?? image
  }
  
  private func applyVignette(to image: CIImage) -> CIImage {
    guard let filter = CIFilter(name: "CIVignette") else { return image }
    filter.setValue(image, forKey: kCIInputImageKey)
    filter.setValue(2.0, forKey: kCIInputRadiusKey)
    filter.setValue(0.2, forKey: kCIInputIntensityKey)
    return filter.outputImage ?? image
  }
  
  private func applyFilmGrain(to image: CIImage) -> CIImage {
    guard let noiseFilter = CIFilter(name: "CIRandomGenerator"),
          let colorMatrix = CIFilter(name: "CIColorMatrix"),
          let blend = CIFilter(name: "CIOverlayBlendMode"),
          let noise = noiseFilter.outputImage?.cropped(to: image.extent) else {
      return image
    }
    
    // Convert noise to visible monochrome grain
    colorMatrix.setValue(noise, forKey: kCIInputImageKey)
    colorMatrix.setValue(CIVector(x: 0.3, y: 0.3, z: 0.3, w: 0), forKey: "inputRVector")
    colorMatrix.setValue(CIVector(x: 0.3, y: 0.3, z: 0.3, w: 0), forKey: "inputGVector")
    colorMatrix.setValue(CIVector(x: 0.3, y: 0.3, z: 0.3, w: 0), forKey: "inputBVector")
    colorMatrix.setValue(CIVector(x: 0, y: 0, z: 0, w: 0.6), forKey: "inputAVector")
    
    guard let monoNoise = colorMatrix.outputImage else { return image }
    
    // Blend grain into image
    blend.setValue(monoNoise, forKey: kCIInputImageKey)
    blend.setValue(image, forKey: kCIInputBackgroundImageKey)
    return blend.outputImage?.cropped(to: image.extent) ?? image
  }
}
