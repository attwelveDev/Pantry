//
//  SpeechToItem.swift
//  Pantry
//
//  Created by Aaron Nguyen on 20/10/2025.
//
//  Based on: https://medium.com/@kamil.tustanowski/speech-recognition-using-the-speech-framework-72d31f4f344a
//

import Speech
internal import Combine

class SpeechToItem: NSObject, SFSpeechRecognizerDelegate, ObservableObject, Observable {
    private let audioEngine = AVAudioEngine()
    private var inputNode: AVAudioInputNode?
    private var speechRecogniser: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioSession: AVAudioSession?
    
    @Published var isProcessing: Bool = false
    @Published var recognisedFoodItem: String?
    @Published var recognisedExpiryDate: Date?
    
    func start() {
        requestAuthorization()
        
        audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession?.setCategory(.record, mode: .measurement, options: .mixWithOthers)
            try audioSession?.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Could not configure audio session, error: \(error.localizedDescription)")
        }
        
        inputNode = audioEngine.inputNode
        
        speechRecogniser = SFSpeechRecognizer()
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let speechRecogniser = speechRecogniser,
              speechRecogniser.isAvailable,
              let recognitionRequest = recognitionRequest,
              let inputNode = inputNode
        else {
            return
        }
        
        speechRecogniser.delegate = self
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }
        
        recognitionTask = speechRecogniser.recognitionTask(with: recognitionRequest) { result, error in
            let parseResult = self.parseString(rawSpeech: result?.bestTranscription.formattedString)
            self.recognisedFoodItem = parseResult.item
            self.recognisedExpiryDate = parseResult.date
            
            guard error != nil || result?.isFinal == true else { return }
            self.stop()
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            isProcessing = true
        } catch {
            print("Could not start audio engine, error: \(error.localizedDescription)")
            stop()
        }
    }
    
    func stop() {
        recognitionTask?.cancel()
        
        audioEngine.stop()
        
        inputNode?.removeTap(onBus: 0)
        try? audioSession?.setActive(false)
        audioSession = nil
        inputNode = nil
        
        isProcessing = false
        
        recognitionRequest = nil
        recognitionTask = nil
        speechRecogniser = nil
    }
    
    private func parseString(rawSpeech: String?) -> (item: String?, date: Date?) {
        guard let rawSpeech = rawSpeech else { return (nil, nil) }
        
        // Expect speech to have format "Add [item] expires [date]"
        
        let words = rawSpeech.split(separator: " ")
        var foodItemStartIndex = 0
        
        // Ignore any words before "add"
        for word in words {
            foodItemStartIndex += 1
            if word.lowercased() == "add" {
                break
            }
        }
        
        // Collect words after the first "add" to be part of the food item name, until a word beginning with "expir", e.g., "expires"
        var foodItemWords: [String] = []
        var expiryDateStartIndex = foodItemStartIndex
        for i in foodItemStartIndex ..< words.count {
            expiryDateStartIndex += 1
            if words[i].lowercased().hasPrefix("expir") {
                break
            }
            
            foodItemWords.append(String(words[i]))
        }
        
        // Collect remaining words to be part of the expiration date string
        var expiryDateWords: [String] = []
        for i in expiryDateStartIndex ..< words.count {
            expiryDateWords.append(String(words[i]))
        }
        
        // Form the item and date strings from the lists
        var foodItem: String = foodItemWords.joined(separator: " ")
        let expiryDate: String = expiryDateWords.joined(separator: " ")
        
        // Capitalise the item string
        if foodItem.count > 0 {
            foodItem = foodItem.prefix(1).capitalized + foodItem.dropFirst()
        }
        
        return (foodItem, convertToDate(expiryDate))
    }
    
    private func convertToDate(_ expiryDateString: String) -> Date? {
        // Get the (first) date from the string, if any
        let detector = try! NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        let matches = detector.matches(in: expiryDateString, range: NSRange(location: 0, length: expiryDateString.utf16.count))
        return matches.first?.date
    }

    private func requestAuthorization() {
        SFSpeechRecognizer.requestAuthorization { status in
            print("Speech authorisation status: \(status)")
        }
    }
}
