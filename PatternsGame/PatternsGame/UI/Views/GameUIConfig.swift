import UIKit

struct GameUIConfig {
    let backgroundColor: UIColor
    let panelColor: UIColor
    let primaryTextColor: UIColor
    let secondaryTextColor: UIColor
    let accentColor: UIColor
    let jadeColor: UIColor
    let dangerColor: UIColor
    let cornerRadius: CGFloat
    let edgeInset: CGFloat
    let compactGap: CGFloat
    let regularGap: CGFloat
    let headerHeight: CGFloat
    let footerHeight: CGFloat
    let buttonHeight: CGFloat
    let titleFontSize: CGFloat
    let bodyFontSize: CGFloat
    let contentMaxWidth: CGFloat

    static func standard() -> GameUIConfig {
        GameUIConfig(
            backgroundColor: UIColor(red: 0.03, green: 0.09, blue: 0.07, alpha: 1),
            panelColor: UIColor(red: 0.08, green: 0.16, blue: 0.13, alpha: 0.94),
            primaryTextColor: UIColor(red: 0.98, green: 0.91, blue: 0.78, alpha: 1),
            secondaryTextColor: UIColor(red: 0.72, green: 0.78, blue: 0.76, alpha: 1),
            accentColor: UIColor(red: 0.94, green: 0.62, blue: 0.24, alpha: 1),
            jadeColor: UIColor(red: 0.18, green: 0.58, blue: 0.42, alpha: 1),
            dangerColor: UIColor(red: 0.86, green: 0.24, blue: 0.22, alpha: 1),
            cornerRadius: 18,
            edgeInset: 18,
            compactGap: 10,
            regularGap: 16,
            headerHeight: 96,
            footerHeight: 136,
            buttonHeight: 48,
            titleFontSize: 28,
            bodyFontSize: 15,
            contentMaxWidth: 430
        )
    }
}
