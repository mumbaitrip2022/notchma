import SwiftUI

/// Compact local-quota pills rendered on the right edge of the collapsed notch
/// when optional Antigravity or Muse quota files are present.
struct CompactQuotaBadges: View {
    let badges: [CompactQuotaBadge]

    var body: some View {
        HStack(spacing: 5) {
            ForEach(badges) { badge in
                HStack(spacing: 3) {
                    Text(badge.tag)
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .foregroundStyle(Palette.text3)
                    Text("\(Int(badge.usedPercent.rounded()))%")
                        .font(.system(size: 10.5, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(usageColor(badge.usedPercent))
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(Capsule().fill(Color.white.opacity(0.08)))
                .help(badge.helpText)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    static func estimatedWidth(for badges: [CompactQuotaBadge]) -> CGFloat {
        guard !badges.isEmpty else { return 0 }
        let widths = badges.map { badge -> CGFloat in
            String(Int(badge.usedPercent.rounded())).count >= 3 ? 50 : 44
        }
        return widths.reduce(0, +) + CGFloat(badges.count - 1) * 5 + 10
    }
}

/// Expanded-notch strip displaying local Antigravity (Gemini / Claude) and Muse quotas
/// with reset countdowns (5h) and reset clock times (weekly). Hidden when empty.
struct LocalQuotaStrip: View {
    let items: [LocalQuotaItem]
    var referenceDate: Date? = nil

    private var grouped: [(provider: LocalQuotaItem.Provider, items: [LocalQuotaItem])] {
        LocalQuotaItem.Provider.allCases.compactMap { p in
            let matches = items.filter { $0.provider == p }
            return matches.isEmpty ? nil : (p, matches)
        }
    }

    var body: some View {
        if !grouped.isEmpty {
            TimelineView(.periodic(from: .now, by: 60)) { ctx in
                let now = referenceDate ?? ctx.date
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(grouped.enumerated()), id: \.offset) { idx, group in
                        if idx > 0 {
                            Rectangle()
                                .fill(Palette.hairline)
                                .frame(height: 1)
                        }
                        HStack(spacing: 10) {
                            Text(group.provider.displayName)
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 50, alignment: .leading)
                                .lineLimit(1)

                            ForEach(group.items) { item in
                                HStack(spacing: 5) {
                                    LimitRing(percent: item.usedPercent, size: 12.5, lineWidth: 2.1)
                                    Text("\(item.windowLabel) \(Int(item.usedPercent.rounded()))%")
                                        .font(.system(size: 11.5, weight: .semibold))
                                        .monospacedDigit()
                                        .foregroundStyle(usageColor(item.usedPercent))
                                        .contentTransition(.numericText())
                                    if let reset = item.displayResetText(now: now), !reset.isEmpty {
                                        Text("↻ \(reset)")
                                            .font(.system(size: 10.5))
                                            .monospacedDigit()
                                            .foregroundStyle(Palette.text3)
                                            .lineLimit(1)
                                    }
                                }
                                .help(helpText(for: item, now: now))
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.surface1))
            }
        }
    }

    private func helpText(for item: LocalQuotaItem, now: Date) -> String {
        var parts = ["\(item.provider.displayName) \(item.windowLabel) \(L10n.Usage.quotaUsed(Int(item.usedPercent.rounded())))"]
        if let plan = item.plan, !plan.isEmpty { parts.append(plan) }
        if let reset = item.tooltipResetText(now: now), !reset.isEmpty { parts.append(reset) }
        return parts.joined(separator: " · ")
    }
}
