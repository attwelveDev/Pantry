//
//  BarcodeScannerView.swift
//  Pantry
//
//  Created by Aaron Nguyen on 15/10/2025.
//

import SwiftUI
import VisionKit

@MainActor
struct BarcodeScannerView: UIViewControllerRepresentable {
    var scannerViewController: DataScannerViewController = DataScannerViewController(recognizedDataTypes: [.barcode()], qualityLevel: .accurate, recognizesMultipleItems: false, isHighFrameRateTrackingEnabled: false, isPinchToZoomEnabled: true, isGuidanceEnabled: true, isHighlightingEnabled: true)
    
    var onScannedBarcode: (String?) -> Void
    
    func makeUIViewController(context: Context) -> DataScannerViewController {
        scannerViewController.delegate = context.coordinator

        context.coordinator.startScanning()
        
        return scannerViewController
    }
    
    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {
        // Required but can be empty
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(self.scannerViewController, self.onScannedBarcode)
    }
    
    class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let scannerViewController: DataScannerViewController
        let onScannedBarcode: (String?) -> Void
        
        var scannerAvailable: Bool {
            DataScannerViewController.isSupported &&
            DataScannerViewController.isAvailable
        }
        
        init(_ scannerViewController: DataScannerViewController, _ onScannedBarcode: @escaping (String?) -> Void) {
            self.scannerViewController = scannerViewController
            self.onScannedBarcode = onScannedBarcode
            
            super.init()
            
            if !self.scannerAvailable {
                self.scannerViewController.dismiss(animated: false)
            }
        }
        
        func startScanning() {
            try? scannerViewController.startScanning()
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            switch item {
            case .barcode(let barcode):
                self.onScannedBarcode(barcode.payloadStringValue)
                self.dismiss()
            default:
                // TODO: handle other cases
                print("Not meant to scan items other than barcodes")
                break
            }
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            let haptic = UIImpactFeedbackGenerator(style: .light)
            haptic.impactOccurred()
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable) {
            // TODO: handle error properly
            print("Scanner unavailable: \(error)")
            self.dismiss()
        }
        
        func dismiss() {
            scannerViewController.stopScanning()
            scannerViewController.dismiss(animated: true)
        }
    }
}
