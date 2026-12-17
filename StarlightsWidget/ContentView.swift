import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var text = "برای دریافت متن، دکمه زیر را بزنید."
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var saveMessage: String?
    @State private var selectedStyle: QuoteWidgetStyle = .light
    @State private var lightSettings = WidgetSettings.defaults(for: .light)
    @State private var darkSettings = WidgetSettings.defaults(for: .dark)

    private var settings: WidgetSettings {
        selectedStyle == .light ? lightSettings : darkSettings
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.085).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    Text("تنظیمات ویجت")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundStyle(.white)
                    Text("ظاهر ویجت سفید و مشکی را جداگانه تنظیم کن.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                    Picker("نوع ویجت", selection: $selectedStyle) {
                        ForEach(QuoteWidgetStyle.allCases) { style in
                            Text(style.title).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 16) {
                        colorRow("رنگ پس‌زمینه", color: colorBinding(background: true))
                        colorRow("رنگ نوشته", color: colorBinding(background: false))
                        settingSlider("اندازه نوشته", value: numberBinding(\.fontSize), range: 10...30, suffix: "pt")
                        settingSlider("فاصله خطوط", value: numberBinding(\.lineSpacing), range: 0...14, suffix: "pt")
                        settingSlider("فاصله از لبه‌ها", value: numberBinding(\.padding), range: 4...28, suffix: "pt")
                    }
                    .padding(18)
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))

                    VStack(spacing: 8) {
                        Text("پیش‌نمایش")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))
                        Text(text)
                            .font(.system(size: settings.fontSize, weight: .medium, design: .rounded))
                            .foregroundStyle(Color(hex: settings.textColor))
                            .multilineTextAlignment(.trailing)
                            .lineSpacing(settings.lineSpacing)
                            .frame(maxWidth: .infinity, minHeight: 125, alignment: .trailing)
                            .padding(settings.padding)
                            .background(Color(hex: settings.backgroundColor), in: RoundedRectangle(cornerRadius: 16))
                    }
                    .environment(\.layoutDirection, .rightToLeft)

                    Button {
                        saveMessage = settings.save(for: selectedStyle)
                            ? "تنظیمات ذخیره شد؛ ویجت برای به‌روزرسانی علامت‌گذاری شد."
                            : "خطا: دسترسی App Group در امضای SideStore فعال نیست؛ ویجت نمی‌تواند تنظیمات برنامه را بخواند."
                    } label: {
                        Text("ذخیره تنظیمات ویجت")
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.purple, in: Capsule())
                    }

                    if let saveMessage {
                        Text(saveMessage)
                            .font(.footnote)
                            .foregroundStyle(saveMessage.hasPrefix("خطا") ? .orange : .green)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        let defaults = WidgetSettings.defaults(for: selectedStyle)
                        if selectedStyle == .light { lightSettings = defaults }
                        else { darkSettings = defaults }
                        saveMessage = defaults.save(for: selectedStyle)
                            ? "تنظیمات پیش‌فرض ذخیره شد."
                            : "خطا: دسترسی App Group در امضای SideStore فعال نیست."
                    } label: {
                        Text("بازگشت به تنظیمات پیش‌فرض")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.7))
                    }

                    if !WidgetSettings.appGroupAvailable {
                        Text("هشدار: برنامه به فضای اشتراکی App Group دسترسی ندارد. تا رفع مشکل امضا، تغییرات به ویجت منتقل نمی‌شوند.")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                            .multilineTextAlignment(.center)
                    }

                    Divider().overlay(.white.opacity(0.15))
                    Text(text)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.trailing)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .environment(\.layoutDirection, .rightToLeft)
                    if let errorMessage {
                        Text(errorMessage).font(.footnote).foregroundStyle(.orange)
                    }
                    Button {
                        Task { await refresh() }
                    } label: {
                        HStack {
                            if isLoading { ProgressView().tint(.white) }
                            Text(isLoading ? "در حال دریافت..." : "دریافت متن جدید")
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.39, green: 0.31, blue: 0.75), in: Capsule())
                    }
                    .disabled(isLoading)
                }
                .padding(24)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            lightSettings = .load(for: .light)
            darkSettings = .load(for: .dark)
        }
        .task { await refresh() }
    }

    private func colorBinding(background: Bool) -> Binding<Color> {
        Binding(
            get: { Color(hex: background ? settings.backgroundColor : settings.textColor) },
            set: { newColor in
                if selectedStyle == .light {
                    if background { lightSettings.backgroundColor = newColor.toHex() }
                    else { lightSettings.textColor = newColor.toHex() }
                } else {
                    if background { darkSettings.backgroundColor = newColor.toHex() }
                    else { darkSettings.textColor = newColor.toHex() }
                }
            }
        )
    }

    private func numberBinding(_ keyPath: WritableKeyPath<WidgetSettings, Double>) -> Binding<Double> {
        Binding(
            get: { settings[keyPath: keyPath] },
            set: { newValue in
                if selectedStyle == .light { lightSettings[keyPath: keyPath] = newValue }
                else { darkSettings[keyPath: keyPath] = newValue }
            }
        )
    }

    private func colorRow(_ title: String, color: Binding<Color>) -> some View {
        HStack {
            Text(title).foregroundStyle(.white)
            Spacer()
            ColorPicker("", selection: color, supportsOpacity: false).labelsHidden()
        }
    }

    private func settingSlider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, suffix: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title).foregroundStyle(.white)
                Spacer()
                Text("\(Int(value.wrappedValue)) \(suffix)")
                    .foregroundStyle(.white.opacity(0.7))
                    .monospacedDigit()
            }
            Slider(value: value, in: range, step: 1)
                .tint(.purple)
        }
    }

    @MainActor
    private func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            text = try await TextAPI.fetch()
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = "دریافت متن ناموفق بود. اتصال اینترنت را بررسی کنید."
        }
    }
}
