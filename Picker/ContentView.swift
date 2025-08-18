//
//  ContentView.swift
//  Picker
//
//  Created by Pranav Talwar on 8/16/25.
//

import SwiftUI
import UIKit

struct TouchCircle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let startTime: Date
}

struct SustainedTouch: Identifiable {
    let id = UUID()
    var position: CGPoint // Make position mutable
    let startTime: Date
    var isActive: Bool = true
    let touchId: String // Track individual touch instances
}

// Multi-touch detection UIView
class MultiTouchView: UIView {
    var onTouchBegan: ((_ touches: Set<UITouch>) -> Void)?
    var onTouchMoved: ((_ touches: Set<UITouch>) -> Void)?
    var onTouchEnded: ((_ touches: Set<UITouch>) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = true
        backgroundColor = UIColor.clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTouchBegan?(touches)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTouchMoved?(touches)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTouchEnded?(touches)
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTouchEnded?(touches)
    }
}

// SwiftUI wrapper for MultiTouchView
struct MultiTouchViewRepresentable: UIViewRepresentable {
    let onTouchBegan: (Set<UITouch>) -> Void
    let onTouchMoved: (Set<UITouch>) -> Void
    let onTouchEnded: (Set<UITouch>) -> Void
    
    func makeUIView(context: Context) -> MultiTouchView {
        let view = MultiTouchView()
        view.onTouchBegan = onTouchBegan
        view.onTouchMoved = onTouchMoved
        view.onTouchEnded = onTouchEnded
        return view
    }
    
    func updateUIView(_ uiView: MultiTouchView, context: Context) {
        // No updates needed
    }
}

struct ContentView: View {
    // Generate a random background color on each app launch
    private let backgroundColor = Color(
        red: Double.random(in: 0.3...0.8),
        green: Double.random(in: 0.3...0.8),
        blue: Double.random(in: 0.3...0.8)
    )
    
    private let randomColor = Color(
        red: Double.random(in: 0.3...0.8),
        green: Double.random(in: 0.3...0.8),
        blue: Double.random(in: 0.3...0.8)
    )
    
    @State private var touchCircles: [TouchCircle] = []
    @State private var animationTimer: Timer?
    
    // Sustained touch tracking
    @State private var sustainedTouches: [SustainedTouch] = []
    @State private var sustainedTouchTimer: Timer?
    
    // Countdown and winner selection
    @State private var countdownValue: Int = 3
    @State private var isCountingDown: Bool = false
    @State private var countdownTimer: Timer?
    @State private var winner: SustainedTouch?
    @State private var showWinner: Bool = false
    
    var body: some View {
        ZStack {
            // Main content
            VStack {
                
                Spacer()
                
                Text("Welcome to Picker")
                    .foregroundColor(.white)
                    .bold()
                    .font(.title)
                    .fontWeight(.medium)
                    .padding(.bottom, 50)
            }
            .padding()
            
            // Touch circles overlay
            ForEach(touchCircles) { circle in
                TouchCircleView(circle: circle)
            }
            
            // Sustained touch indicators
            ForEach(sustainedTouches) { touch in
                if touch.isActive {
                    Circle()
                        .fill(getCircleColor(for: touch))
                        .frame(width: 80, height: 80)
                        .position(touch.position)
                        .scaleEffect(isWinnerCircle(touch) ? 1.3 : 1.0)
                        .animation(.bouncy(duration: 0.5), value: winner?.id)
                }
            }
            
            // Countdown display
            if isCountingDown {
                VStack {
                    Text("\(countdownValue)")
                        .font(.system(size: 100, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(isCountingDown ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 0.5), value: countdownValue)
                }
            }
            
            // Winner display
            if showWinner {
                VStack(spacing: 10) {
                    Text("WINNER!")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.green)
                        .animation(.bouncy, value: showWinner)
                    
                    Text("or should I say loser...")
                        .foregroundColor(.red)
                        .font(.title3)
                        .bold(true)
                        .fontWeight(.medium)
                        .animation(.bouncy, value: showWinner)
                }
            }
            
            // Multi-touch overlay
            MultiTouchViewRepresentable(
                onTouchBegan: handleMultiTouchBegan,
                onTouchMoved: handleMultiTouchMoved,
                onTouchEnded: handleMultiTouchEnded
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundColor)
        .ignoresSafeArea()
        .onAppear {
            startAnimationTimer()
        }
        .onDisappear {
            stopAnimationTimer()
        }
    }
    
    private func addTouchCircle(at position: CGPoint) {
        let newCircle = TouchCircle(position: position, startTime: Date())
        touchCircles.append(newCircle)
    }
    
    private func startAnimationTimer() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            let now = Date()
            touchCircles.removeAll { circle in
                now.timeIntervalSince(circle.startTime) > 1.0
            }
        }
    }
    
    private func stopAnimationTimer() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
    
    // Multi-touch handlers
    private func handleMultiTouchBegan(_ touches: Set<UITouch>) {
        for touch in touches {
            let location = touch.location(in: touch.view)
            let touchId = String(describing: touch)
            
            // Add ripple circle
            addTouchCircle(at: location)
            
            // Add sustained touch with unique ID
            let newTouch = SustainedTouch(
                position: location,
                startTime: Date(),
                touchId: touchId
            )
            sustainedTouches.append(newTouch)
            
            // Keep only the 6 most recent touches
            if sustainedTouches.count > 6 {
                sustainedTouches.removeFirst(sustainedTouches.count - 6)
            }
        }
        
        // Restart countdown whenever new touch is detected (if we have 2+ touches)
        if sustainedTouches.count >= 2 && !showWinner {
            restartCountdown()
        }
    }
    
    private func handleMultiTouchMoved(_ touches: Set<UITouch>) {
        for touch in touches {
            let location = touch.location(in: touch.view)
            let touchId = String(describing: touch)
            
            // Add ripple circle for movement
            addTouchCircle(at: location)
            
            // Update sustained touch position by creating a new array to trigger SwiftUI update
            if let index = sustainedTouches.firstIndex(where: { $0.touchId == touchId && $0.isActive }) {
                var updatedTouch = sustainedTouches[index]
                updatedTouch.position = location
                sustainedTouches[index] = updatedTouch
            }
        }
    }
    
    private func handleMultiTouchEnded(_ touches: Set<UITouch>) {
        for touch in touches {
            let touchId = String(describing: touch)
            
            // Remove specific sustained touches immediately
            sustainedTouches.removeAll { $0.touchId == touchId }
        }
        
        // Check if we should stop countdown immediately
        let activeTouches = sustainedTouches.filter { $0.isActive }
        if activeTouches.isEmpty {
            stopCountdown()
        }
    }
    
    private func startSustainedTouchTimer() {
        sustainedTouchTimer?.invalidate()
        sustainedTouchTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            checkForSustainedTouches()
        }
    }
    
    private func checkForSustainedTouches() {
        let now = Date()
        let activeTouches = sustainedTouches.filter { $0.isActive && now.timeIntervalSince($0.startTime) >= 3.0 }
        
        // Start countdown if we have 2 or more sustained touches and aren't already counting down
        if activeTouches.count >= 2 && !isCountingDown && !showWinner {
            startCountdown(with: activeTouches)
        }
    }
    
    private func startCountdown(with touches: [SustainedTouch]) {
        isCountingDown = true
        countdownValue = 3
        
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            countdownValue -= 1
            
            if countdownValue == 0 {
                timer.invalidate()
                // Select winner from all currently active touches, not just the original ones
                let currentActiveTouches = sustainedTouches.filter { $0.isActive }
                selectWinner(from: currentActiveTouches)
            }
        }
    }
    
    private func restartCountdown() {
        // Stop any existing countdown
        countdownTimer?.invalidate()
        countdownTimer = nil
        
        // Reset and start new countdown immediately
        isCountingDown = true
        countdownValue = 3
        
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            countdownValue -= 1
            
            if countdownValue == 0 {
                timer.invalidate()
                // Select winner from all currently active touches
                let currentActiveTouches = sustainedTouches.filter { $0.isActive }
                selectWinner(from: currentActiveTouches)
            }
        }
    }
    
    private func selectWinner(from touches: [SustainedTouch]) {
        guard let randomWinner = touches.randomElement() else { return }
        
        winner = randomWinner
        isCountingDown = false
        showWinner = true
        
        // Hide winner after 3 seconds and reset
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            resetGame()
        }
    }
    
    private func stopCountdown() {
        isCountingDown = false
        countdownTimer?.invalidate()
        countdownTimer = nil
        countdownValue = 3
    }
    
    private func resetGame() {
        showWinner = false
        winner = nil
        sustainedTouches.removeAll()
        stopCountdown()
        sustainedTouchTimer?.invalidate()
        sustainedTouchTimer = nil
    }
    
    // Helper functions for circle appearance
    private func getCircleColor(for touch: SustainedTouch) -> Color {
        if showWinner && winner?.id == touch.id {
            return Color.green.opacity(0.9)
        } else {
            return randomColor.opacity(0.7)
        }
    }
    
    private func isWinnerCircle(_ touch: SustainedTouch) -> Bool {
        return showWinner && winner?.id == touch.id
    }
}

struct TouchCircleView: View {
    let circle: TouchCircle
    @State private var animationScale: Double = 0.0
    @State private var animationOpacity: Double = 1.0
    
    var body: some View {
        Circle()
            .fill(Color.white.opacity(0.8))
            .frame(width: 60, height: 60)
            .scaleEffect(animationScale)
            .opacity(animationOpacity)
            .position(circle.position)
            .onAppear {
                withAnimation(.easeOut(duration: 1.0)) {
                    animationScale = 2.0
                    animationOpacity = 0.0
                }
            }
    }
}

#Preview {
    ContentView()
}
