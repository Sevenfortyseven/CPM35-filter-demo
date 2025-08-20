import SwiftUI
import PhotosUI
import CoreImage

class ImageProcessor: ObservableObject {
  @Published var originalImage: UIImage?
  @Published var filteredImage: UIImage?
  @Published var isProcessing = false
  @Published var processingTime: TimeInterval = 0
  
  private let filter = CPM35Filter()
  
  func loadImage(from item: PhotosPickerItem?) async {
    guard let item = item else { return }
    
    guard let data = try? await item.loadTransferable(type: Data.self),
          let uiImage = UIImage(data: data) else { return }
    
    await MainActor.run {
      self.originalImage = uiImage
      self.applyFilter()
    }
  }
  
  func loadImage(named name: String) {
    if let uiImage = UIImage(named: name) {
      originalImage = uiImage
      applyFilter()
    }
  }
  
  func loadImageFromFile(at url: URL) {
    if let data = try? Data(contentsOf: url),
       let uiImage = UIImage(data: data) {
      originalImage = uiImage
      applyFilter()
    }
  }
  
  func applyFilter() {
    guard let original = originalImage else {
      print("ImageProcessor: No original image to process")
      return
    }
    
    print("ImageProcessor: Starting CPM35 filter processing")
    isProcessing = true
    
    let startTime = Date()
    
    DispatchQueue.global(qos: .userInitiated).async { [weak self] in
      guard let self = self else { return }
      
      let filtered = self.filter.apply(to: original)
      let processingTime = Date().timeIntervalSince(startTime)
      
      DispatchQueue.main.async {
        if let filtered = filtered {
          print("ImageProcessor: Filter applied successfully in \(processingTime) seconds")
          self.filteredImage = filtered
          self.processingTime = processingTime
        } else {
          print("ImageProcessor: ERROR - Filter returned nil")
          self.filteredImage = nil
        }
        self.isProcessing = false
      }
    }
  }
  
  func saveFilteredImage() -> Bool {
    guard let image = filteredImage else { return false }
    
    UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    return true
  }
  
  func resetImages() {
    originalImage = nil
    filteredImage = nil
  }
}
