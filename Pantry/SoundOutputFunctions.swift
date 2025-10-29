//
//  SuccessEffect.swift
//  Pantry
//
//  Created by Aaron Nguyen on 21/10/2025.
//

import SwiftUI
import AVFoundation

private var audioPlayer: AVAudioPlayer?
private let synthesiser = AVSpeechSynthesizer()

private func activateAudioSession() {
    do {
        try AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        try AVAudioSession.sharedInstance().setActive(true)
    } catch {
        print("Could not activate audio session: \(error.localizedDescription)")
    }
}

private func deactivateAudioSession() {
    do {
        try AVAudioSession.sharedInstance().setActive(false)
    } catch {
        print("Could not start audio session: \(error.localizedDescription)")
    }
}

public func playSuccessEffect() {
    guard let url = Bundle.main.url(forResource: "success_sfx", withExtension: ".mp3") else { return }
    
    activateAudioSession()
    
    do {
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        audioPlayer?.enableRate = true
        audioPlayer?.rate = 0.725
        audioPlayer?.prepareToPlay()
        audioPlayer?.play()
    } catch {
        print("Error playing success sound: \(error.localizedDescription)")
    }
    
//    deactivateAudioSession()
    
    let haptic = UINotificationFeedbackGenerator()
    haptic.notificationOccurred(.success)
}

public func playFailureEffect() {
    guard let url = Bundle.main.url(forResource: "failure_sfx", withExtension: ".mp3") else { return }
    
    activateAudioSession()
    
    do {
        audioPlayer = try AVAudioPlayer(contentsOf: url)
//        audioPlayer?.enableRate = true
//        audioPlayer?.rate = 0.725
        audioPlayer?.prepareToPlay()
        audioPlayer?.play()
    } catch {
        print("Error playing success sound: \(error.localizedDescription)")
    }
    
    let haptic = UINotificationFeedbackGenerator()
    haptic.notificationOccurred(.error)
}

func speakAloudFood(_ food: Food, pointsChange: Int) {
    // Speak a natural representation of the expiry date (e.g., "in about 3 days")
    let dateFormatter = DateComponentsFormatter()
    dateFormatter.unitsStyle = .full
    dateFormatter.includesApproximationPhrase = true
    dateFormatter.includesTimeRemainingPhrase = false
    dateFormatter.allowedUnits = [.day, .weekOfMonth, .month, .year]
    dateFormatter.maximumUnitCount = 1
    // food.expiryDate.formatted(.dateTime.weekday(.wide).day().month(.wide).year())
    var speech = "Added \(food.name)"
    
    let dateOrder = Calendar.current.compare(food.expiryDate, to: Date(), toGranularity: .day)
    switch dateOrder {
    case .orderedAscending:
        speech += ". Oh no! It's already expired!"
    case .orderedSame:
        speech += ". Hurry up! It's expiring today!"
    case .orderedDescending:
        if let formattedTime = dateFormatter.string(from: Date(), to: food.expiryDate) {
            speech += ", expires in \(formattedTime)."
        } else {
            speech += "."
        }
        
        if food.expiryDate <= Date().addingTimeInterval(60 * 60 * 24 * 7) {  // Within 7 days
            speech += " Keep an eye on it, it's expiring soon!"
        }
    }
    
    if pointsChange > 0 {
        speech += " You gained \(pointsChange) points!"
    } else if pointsChange < 0 {
        speech += " You lost \(-pointsChange) points!"
    }
    
    speak(speech: speech)
}

private func speak(speech: String) {
    activateAudioSession()
    
    let utterance = AVSpeechUtterance(string: speech)
    utterance.voice = AVSpeechSynthesisVoice(language: "en-AU")
    synthesiser.speak(utterance)
    
//    deactivateAudioSession()
}
