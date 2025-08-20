//
//  ContentView.swift
//  photo_filter_demo
//
//  Created by Aleksandre Khubuluri on 20.08.25.
//

import SwiftUI
import PhotosUI

struct ContentView: View {
  @StateObject private var processor = ImageProcessor()
  @State private var selectedItem: PhotosPickerItem?
  @State private var showComparison = false
  @State private var savedSuccessfully = false
  
  var body: some View {
    NavigationView {
      VStack(spacing: 20) {
        if processor.originalImage != nil || processor.filteredImage != nil {
          imageDisplay
        } else {
          emptyState
        }
        
        controlButtons
      }
      .padding()
      .navigationTitle("CPM35 Filter Demo")
      .navigationBarTitleDisplayMode(.inline)
    }
    .onAppear {
      loadDemoImage()
    }
  }
  
  @ViewBuilder
  private var imageDisplay: some View {
    GeometryReader { geometry in
      if showComparison {
        HStack(spacing: 0) {
          if let original = processor.originalImage {
            Image(uiImage: original)
              .resizable()
              .scaledToFit()
              .frame(width: geometry.size.width / 2)
              .overlay(alignment: .bottom) {
                Text("Original")
                  .font(.caption)
                  .padding(4)
                  .background(.regularMaterial)
                  .cornerRadius(4)
                  .padding(8)
              }
          }
          
          if let filtered = processor.filteredImage {
            Image(uiImage: filtered)
              .resizable()
              .scaledToFit()
              .frame(width: geometry.size.width / 2)
              .overlay(alignment: .bottom) {
                Text("CPM35 Filter")
                  .font(.caption)
                  .padding(4)
                  .background(.regularMaterial)
                  .cornerRadius(4)
                  .padding(8)
              }
          }
        }
      } else {
        if let filtered = processor.filteredImage {
          Image(uiImage: filtered)
            .resizable()
            .scaledToFit()
            .overlay(alignment: .bottom) {
              Text("CPM35 Filter Applied")
                .font(.caption)
                .padding(4)
                .background(.regularMaterial)
                .cornerRadius(4)
                .padding(8)
            }
        } else if processor.isProcessing {
          ProgressView("Processing...")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
      }
    }
  }
  
  @ViewBuilder
  private var emptyState: some View {
    VStack(spacing: 20) {
      Image(systemName: "photo.on.rectangle.angled")
        .font(.system(size: 80))
        .foregroundColor(.gray)
      
      Text("Select a photo to apply\nCPM35 filter")
        .multilineTextAlignment(.center)
        .foregroundColor(.gray)
    }
    .frame(maxHeight: .infinity)
  }
  
  @ViewBuilder
  private var controlButtons: some View {
    VStack(spacing: 15) {
      PhotosPicker(
        selection: $selectedItem,
        matching: .images,
        photoLibrary: .shared()
      ) {
        Label("Choose Photo", systemImage: "photo")
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.borderedProminent)
      .controlSize(.large)
      .onChange(of: selectedItem) {
        Task {
          await processor.loadImage(from: selectedItem)
        }
      }
      
      if processor.originalImage != nil && processor.filteredImage != nil {
        Toggle("Show Comparison", isOn: $showComparison)
          .toggleStyle(.button)
          .buttonStyle(.bordered)
          .controlSize(.regular)
      }
      
      if processor.originalImage != nil {
        Button(action: {
          processor.resetImages()
          selectedItem = nil
          showComparison = false
        }) {
          Label("Reset", systemImage: "arrow.clockwise")
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.regular)
      }
    }
    .padding(.horizontal)
  }
  
  private func loadDemoImage() {
    let imagePath = "/Users/aleksandre/Development/photo_filter_demo/thumb_IMG_2236.jpg"
    let imageURL = URL(fileURLWithPath: imagePath)
    processor.loadImageFromFile(at: imageURL)
  }
}

#Preview {
  ContentView()
}
