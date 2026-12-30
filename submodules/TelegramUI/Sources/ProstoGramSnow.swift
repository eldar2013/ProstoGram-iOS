import Foundation
import UIKit
import QuartzCore
import Postbox
import SwiftSignalKit
import TelegramCore

final class ProstoGramSnowController {
    private let accountPeerId: PeerId
    private let emitterLayer = CAEmitterLayer()
    private let cell = CAEmitterCell()
    private var settingsDisposable: Disposable?
    private var boundsSize: CGSize = .zero

    private static let snowflakeImage: CGImage? = {
        let size = CGSize(width: 14.0, height: 14.0)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(UIColor(white: 1.0, alpha: 0.9).cgColor)
        context.fillEllipse(in: CGRect(x: 4.0, y: 4.0, width: 6.0, height: 6.0))
        context.setStrokeColor(UIColor(white: 1.0, alpha: 0.7).cgColor)
        context.setLineWidth(1.0)
        context.setLineCap(.round)
        for index in 0 ..< 6 {
            let angle = CGFloat(index) * .pi / 3.0
            let inner = CGPoint(x: 7.0 + cos(angle) * 2.0, y: 7.0 + sin(angle) * 2.0)
            let outer = CGPoint(x: 7.0 + cos(angle) * 6.5, y: 7.0 + sin(angle) * 6.5)
            context.move(to: inner)
            context.addLine(to: outer)
            context.strokePath()
        }
        let image = UIGraphicsGetImageFromCurrentImageContext()?.cgImage
        UIGraphicsEndImageContext()
        return image
    }()

    init(accountPeerId: PeerId) {
        self.accountPeerId = accountPeerId

        self.emitterLayer.zPosition = 10000.0
        self.emitterLayer.masksToBounds = false
        self.emitterLayer.isHidden = true
        self.emitterLayer.allowsGroupOpacity = true
        self.emitterLayer.emitterShape = .rectangle
        self.emitterLayer.emitterMode = .surface

        self.cell.name = "prostogramSnow"
        self.cell.contents = ProstoGramSnowController.snowflakeImage
        self.cell.contentsScale = UIScreen.main.scale
        self.cell.emissionLongitude = .pi / 2.0
        self.cell.lifetime = 30.0
        self.cell.lifetimeRange = 10.0

        self.settingsDisposable = (ProstoGramSettingsStore.signal(accountPeerId: accountPeerId)
        |> deliverOnMainQueue).start(next: { [weak self] settings in
            self?.apply(settings)
        })
    }

    deinit {
        self.settingsDisposable?.dispose()
        self.emitterLayer.removeFromSuperlayer()
    }

    func attach(to hostLayer: CALayer, bounds: CGRect) {
        if self.emitterLayer.superlayer !== hostLayer {
            self.emitterLayer.removeFromSuperlayer()
            hostLayer.addSublayer(self.emitterLayer)
        }
        self.updateBounds(bounds)
        self.apply(ProstoGramSettingsStore.current(accountPeerId: self.accountPeerId))
    }

    func updateBounds(_ bounds: CGRect) {
        self.boundsSize = bounds.size
        self.emitterLayer.frame = bounds
        if bounds.width > 0.0 {
            self.emitterLayer.emitterPosition = CGPoint(x: bounds.midX, y: -12.0)
            self.emitterLayer.emitterSize = CGSize(width: max(bounds.width * 1.4, 1.0), height: 1.0)
        }
    }

    private func apply(_ settings: ProstoGramSettings) {
        if !settings.snowEnabled {
            self.emitterLayer.isHidden = true
            self.emitterLayer.emitterCells = nil
            return
        }
        let speed = CGFloat(settings.snowSpeed)
        let blizzard = settings.blizzardEnabled
        self.cell.birthRate = Float(blizzard ? 40.0 : 12.0)
        self.cell.velocity = 105.0 * speed * (blizzard ? 1.8 : 1.0)
        self.cell.velocityRange = 35.0 * speed
        self.cell.emissionRange = blizzard ? 0.55 : 0.25
        self.cell.xAcceleration = blizzard ? 85.0 : 18.0
        self.cell.yAcceleration = 30.0
        self.cell.scale = 0.45
        self.cell.scaleRange = 0.35
        self.cell.scaleSpeed = -0.015
        self.cell.alphaRange = 0.4
        self.cell.alphaSpeed = -0.02
        self.cell.spin = 0.7
        self.cell.spinRange = 1.2
        self.emitterLayer.emitterCells = [self.cell]
        self.emitterLayer.isHidden = false
    }
}
