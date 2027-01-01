import AppKit
import SwiftUI

/// First-run tour, hosted by the pet. Six short steps; connecting agents and the
/// sample approval are real interactions, not slides.
struct TourView: View {
    @ObservedObject var ui: NotchUI
    @ObservedObject var prefs: Prefs
    @ObservedObject var ledger: DayLedger
    let pet: PetBrain
    var connectAll: () -> Void
    var setAgent: (Agent, Bool) -> Void
    var finish: () -> Void

    @State private var step = 0
    @State private var tried: Bool?          // the sample approval: allowed / denied
    @State private var forward = true
    private let steps = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            BandRow(gap: ui.cameraGap) {
                Text(step == 0 ? L10n.Tour.welcome : L10n.Tour.progress(step + 1, steps))
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                    .contentTransition(.numericText())
            } trailing: {
                if step < steps - 1 {
                    Button(L10n.Tour.skip) { finish() }
                        .buttonStyle(NBButtonStyle(kind: .plain, compact: true))
                }
            }
            .frame(height: max(ui.bandHeight, 30))
            .padding(.horizontal, 8)

            HStack(alignment: .top, spacing: 18) {
                petStage
                VStack(alignment: .leading, spacing: 10) {
                    page
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(step)
                .transition(.asymmetric(
                    insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                    removal: .opacity))
            }
            .padding(18)
            .frame(minHeight: 196, alignment: .top)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.surface1))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            footer
        }
        .animation(NotchUI.motion, value: step)
        .onAppear { pet.poke() }
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: .init("NBTourStep"))) { n in
            if let s = n.object as? Int { go(s - step) }
        }
        #endif
    }

    // MARK: the pet

    private var petStage: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.surface3)
                PetView(brain: pet, pixel: 4, roams: false, ground: 2)
                    .frame(width: 96, height: 80)
                    .contentShape(Rectangle())
                    .onTapGesture { pet.pet() }
            }
            .frame(width: 104, height: 96)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            Text(ledger.petName)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Palette.text2)
        }
        .help(L10n.Tour.petHelp(ledger.petName))
    }

    // MARK: pages

    @ViewBuilder private var page: some View {
        switch step {
        case 0:
            title(L10n.Tour.hi(ledger.petName))
            para(L10n.Tour.intro)
            note(ledger.level == 0 ? L10n.Tour.stillEgg : L10n.Tour.levelCounting(ledger.level))
        case 1:
            title(L10n.Tour.plugAgents)
            VStack(spacing: 6) { ForEach(Agent.allCases) { agentRow($0) } }
            if Agent.allCases.contains(where: { NotchController.agentDetected($0) && !prefs.installed.contains($0) }) {
                Button { connectAll() } label: { Label(L10n.Tour.connectAll, systemImage: "bolt.fill") }
                    .buttonStyle(NBButtonStyle(kind: .primary, compact: true))
            }
            note(L10n.Tour.settingsUntouched)
        case 2:
            title(L10n.Tour.approveAnywhere)
            para(L10n.Tour.approvePara)
            sampleApproval
        case 3:
            title(L10n.Tour.glance)
            VStack(alignment: .leading, spacing: 7) {
                MiniPill(kind: .working)
                MiniPill(kind: .asking)
                MiniPill(kind: .done)
            }
            note(L10n.Tour.glanceNote)
        case 4:
            title(L10n.Tour.dayPrinted)
            para(L10n.Tour.dayPrintedPara)
            HStack(spacing: 8) {
                Image(systemName: "hand.point.up.left.fill").foregroundStyle(Palette.text3)
                Text(L10n.Tour.shortcutJump)
                    .font(.system(size: 12, weight: .medium)).foregroundStyle(Palette.text2)
            }
        default:
            title(L10n.Tour.allSet)
            PillToggle(label: L10n.Tour.openAtLogin,
                       isOn: Binding(get: { prefs.launchAtLogin }, set: { prefs.launchAtLogin = $0 }))
            PillToggle(label: L10n.Tour.softSounds, isOn: $prefs.sounds)
            note(L10n.Tour.gearMenuNote)
        }
    }

    private func title(_ t: String) -> some View {
        Text(t).font(.system(size: 19, weight: .bold, design: .rounded)).foregroundStyle(.white)
    }

    private func para(_ t: String) -> some View {
        Text(t).font(.system(size: 12.5)).foregroundStyle(Palette.text2).fixedSize(horizontal: false, vertical: true)
    }

    private func note(_ t: String) -> some View {
        Text(t).font(.system(size: 11.5)).foregroundStyle(Palette.text3).fixedSize(horizontal: false, vertical: true)
    }

    private func agentRow(_ a: Agent) -> some View {
        let detected = NotchController.agentDetected(a)
        let on = prefs.installed.contains(a)
        return HStack(spacing: 10) {
            AgentTile(agent: a, size: 24)
            Text(a.name).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(detected ? .white : Palette.text3)
            Spacer(minLength: 6)
            if on {
                Label(L10n.Tour.connected, systemImage: "checkmark.circle.fill")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Color.success)
                    .transition(.scale.combined(with: .opacity))
            } else if detected {
                Button(L10n.Home.connect) { setAgent(a, true) }
                    .buttonStyle(NBButtonStyle(kind: .secondary, compact: true))
            } else {
                Text(L10n.Tour.notInstalled).font(.system(size: 11.5)).foregroundStyle(Palette.text3)
            }
        }
        .animation(NotchUI.motion, value: on)
    }

    private var sampleApproval: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Text("$").foregroundStyle(Palette.text3)
                Text("npm test").foregroundStyle(.white)
                Spacer()
                Text(L10n.Tour.sample).font(.system(size: 10, weight: .bold)).foregroundStyle(Palette.text3)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Capsule().stroke(Palette.hairline))
            }
            .font(.system(size: 12, design: .monospaced))
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.code))
            if let tried {
                Label(tried ? L10n.Tour.allowedSample : L10n.Tour.deniedSample,
                      systemImage: tried ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tried ? Color.success : Palette.text2)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
            } else {
                HStack(spacing: 8) {
                    Button { answer(false) } label: { HStack(spacing: 5) { Text(L10n.Approval.deny); Text("⌃⌥N").opacity(0.5) } }
                        .buttonStyle(NBButtonStyle(kind: .secondary, compact: true))
                    Button { answer(true) } label: { HStack(spacing: 5) { Text(L10n.Approval.allow); Text("⌃⌥Y").opacity(0.5) } }
                        .buttonStyle(NBButtonStyle(kind: .primary, compact: true))
                }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: tried)
    }

    private func answer(_ allow: Bool) {
        tried = allow
        if allow { pet.pet() }
    }

    // MARK: footer

    private var footer: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                ForEach(0..<steps, id: \.self) { i in
                    Capsule()
                        .fill(i == step ? Color.white : Palette.surface3)
                        .frame(width: i == step ? 18 : 6, height: 6)
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: step)
            Spacer()
            if step > 0 {
                Button(L10n.Common.back) { go(-1) }
                    .buttonStyle(NBButtonStyle(kind: .secondary, compact: true))
            }
            Button {
                if step == steps - 1 { finish() } else { go(1) }
            } label: {
                Text(step == 0 ? L10n.Tour.letsGo : step == steps - 1 ? L10n.Tour.startCoding : L10n.Tour.next)
            }
            .buttonStyle(NBButtonStyle(kind: .primary, compact: true))
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 2)
    }

    private func go(_ delta: Int) {
        forward = delta > 0
        step = min(max(0, step + delta), steps - 1)
        if step == steps - 1 { pet.party() } else { pet.poke() }
    }
}

/// A solid switch that reads clearly even when the notch isn't the active window.
struct PillToggle: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(spacing: 10) {
                ZStack(alignment: isOn ? .trailing : .leading) {
                    Capsule().fill(isOn ? Color.white : Palette.surface3)
                    Circle().fill(isOn ? Color.black : Color.white.opacity(0.85))
                        .padding(2.5)
                }
                .frame(width: 32, height: 19)
                Text(label).font(.system(size: 12.5)).foregroundStyle(.white)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.28, dampingFraction: 0.75), value: isOn)
    }
}

/// A small static picture of the collapsed notch, for the tour.
struct MiniPill: View {
    enum Kind { case working, asking, done }
    let kind: Kind

    var body: some View {
        HStack(spacing: 7) {
            switch kind {
            case .working:
                Image(systemName: "asterisk").font(.system(size: 11, weight: .heavy)).foregroundStyle(Color.claude)
                Text("checkout").fontWeight(.semibold).foregroundStyle(.white)
                Text(L10n.Tour.runningTests).foregroundStyle(Palette.text2)
                Spacer(minLength: 4)
                Text("3/5").monospacedDigit().foregroundStyle(Palette.text2)
            case .asking:
                Circle().fill(Color.approval).frame(width: 7, height: 7)
                Text("api").fontWeight(.semibold).foregroundStyle(.white)
                Text(L10n.Status.wantsTo(L10n.t("run a command", "运行命令"))).foregroundStyle(Color.approval)
                Spacer(minLength: 4)
            case .done:
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.black, Color.success)
                Text("landing").fontWeight(.semibold).foregroundStyle(.white)
                Text(L10n.Status.done).foregroundStyle(Color.success)
                Spacer(minLength: 4)
            }
        }
        .font(.system(size: 11.5))
        .padding(.horizontal, 12)
        .frame(width: 280, height: 26)
        .background(NotchShape(topRadius: 5, bottomRadius: 13).fill(Color.black))
    }
}
