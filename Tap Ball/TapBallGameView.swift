//
//  TapBallGameView.swift
//  Tap Ball
//
//  Created by Ricky Vishwas on 05/05/26.
//

import SwiftUI
import AVFoundation

struct TapBallGameView: View {
    
    @State private var score = 0
    @State private var timeLeft = 30
    @State private var isGameOver = false
    
    @State private var ballX: CGFloat = 120
    @State private var ballY: CGFloat = 250
    @State private var ballSize: CGFloat = 80
    
    @State private var timer: Timer?
    @State private var clickPlayer: AVAudioPlayer?
    @State private var gameOverPlayer: AVAudioPlayer?
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.09, blue: 0.16),
                    Color.blue,
                    Color.cyan
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                Text("Tap The Ball")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)
                
                HStack {
                    GameInfoCard(title: "Score", value: "\(score)")
                    Spacer()
                    GameInfoCard(title: "Time", value: "\(timeLeft)s")
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color.white.opacity(0.12))
                    
                    if !isGameOver {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.yellow,
                                        Color.orange,
                                        Color(red: 0.9, green: 0.25, blue: 0.0)
                                    ],
                                    center: .center,
                                    startRadius: 5,
                                    endRadius: ballSize
                                )
                            )
                            .frame(width: ballSize, height: ballSize)
                            .shadow(radius: 16)
                            .position(x: ballX, y: ballY)
                            .onTapGesture {
                                score += 1
                                moveBall()
                                playClickSound()
                            }
                            .animation(.easeInOut(duration: 0.2), value: ballSize)
                    } else {
                        GameOverView(score: score) {
                            restartGame()
                        }
                    }
                }
                .padding(20)
            }
        }
        .onAppear {
            loadSounds()
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private func startTimer() {
        timer?.invalidate()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeLeft > 0 {
                timeLeft -= 1
            } else {
                timer?.invalidate()
                isGameOver = true
                playGameOverSound()
            }
        }
    }
    
    private func moveBall() {
        ballX = CGFloat.random(in: 45...300)
        ballY = CGFloat.random(in: 80...500)
        ballSize = CGFloat.random(in: 55...95)
    }
    
    private func restartGame() {
        score = 0
        timeLeft = 30
        isGameOver = false
        moveBall()
        startTimer()
    }
    
    private func loadSounds() {
        clickPlayer = loadAudio(name: "click", type: "wav")
        gameOverPlayer = loadAudio(name: "clk", type: "mp3")
    }
    
    private func loadAudio(name: String, type: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: type) else {
            return nil
        }
        
        return try? AVAudioPlayer(contentsOf: url)
    }
    
    private func playClickSound() {
        clickPlayer?.stop()
        clickPlayer?.currentTime = 0
        clickPlayer?.play()
    }
    
    private func playGameOverSound() {
        gameOverPlayer?.stop()
        gameOverPlayer?.currentTime = 0
        gameOverPlayer?.play()
    }
}

struct GameInfoCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(title)
                .foregroundColor(.white.opacity(0.8))
            
            Text(value)
                .foregroundColor(.white)
                .font(.system(size: 26, weight: .bold))
        }
        .frame(width: 150)
        .padding()
        .background(Color.white.opacity(0.18))
        .cornerRadius(18)
    }
}

struct GameOverView: View {
    let score: Int
    let onRestart: () -> Void
    
    var body: some View {
        VStack {
            Text("Game Over")
                .foregroundColor(.white)
                .font(.system(size: 36, weight: .bold))
            
            Text("Your Score: \(score)")
                .foregroundColor(.white)
                .font(.system(size: 24))
                .padding(.top, 12)
            
            Button(action: onRestart) {
                Text("Restart Game")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.blue)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .cornerRadius(50)
            }
            .padding(.top, 28)
        }
    }
}
