import SwiftUI

struct ContentView: View {
    @AppStorage("snowEnabled") private var snowEnabled: Bool = true
    @AppStorage("snowIntensity") private var intensityRaw: String = SnowIntensity.normal.rawValue
    @AppStorage("snowdriftsEnabled") private var snowdriftsEnabled: Bool = true
    @AppStorage("windEnabled") private var windEnabled: Bool = true
    @AppStorage("largeFlakesEnabled") private var largeFlakesEnabled: Bool = true
    @AppStorage("frostEnabled") private var frostEnabled: Bool = false
    
    private var selectedIntensity: SnowIntensity {
        get { SnowIntensity(rawValue: intensityRaw) ?? .normal }
        set { intensityRaw = newValue.rawValue }
    }
    
    private let cardBackground = Color(red: 28/255, green: 28/255, blue: 30/255) // #1C1C1E
    private let dividerColor = Color(white: 1.0).opacity(0.10)
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Карточка 1: Основное описание и тумблер «Снегопад»
                        settingsCard {
                            VStack(spacing: 0) {
                                HStack(alignment: .top, spacing: 14) {
                                    SnowAppIconView()
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Снег")
                                            .font(.headline)
                                            .foregroundStyle(.white)
                                        
                                        Text("Включите снегопад, чтобы снежинки падали поверх меню. Выберите силу снегопада и добавьте сугробы.")
                                            .font(.subheadline)
                                            .foregroundStyle(Color(white: 0.62))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, 16)
                                .padding(.top, 18)
                                .padding(.bottom, 16)
                                
                                Divider()
                                    .overlay(dividerColor)
                                    .padding(.leading, 16)
                                
                                Toggle(isOn: $snowEnabled) {
                                    Text("Снегопад")
                                        .font(.body)
                                        .foregroundStyle(.white)
                                }
                                .tint(.green)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                            }
                        }
                        
                        // Секция «Сила снегопада»
                        VStack(alignment: .leading, spacing: 8) {
                            sectionHeader("Сила снегопада")
                            
                            settingsCard {
                                VStack(spacing: 0) {
                                    ForEach(Array(SnowIntensity.allCases.enumerated()), id: \.element.id) { index, option in
                                        Button {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                intensityRaw = option.rawValue
                                            }
                                        } label: {
                                            HStack {
                                                Text(option.title)
                                                    .font(.body)
                                                    .foregroundStyle(.white)
                                                Spacer()
                                                if selectedIntensity == option {
                                                    Image(systemName: "checkmark")
                                                        .font(.body.weight(.semibold))
                                                        .foregroundStyle(.blue)
                                                }
                                            }
                                            .contentShape(Rectangle())
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 13)
                                        }
                                        .buttonStyle(.plain)
                                        
                                        if index < SnowIntensity.allCases.count - 1 {
                                            Divider()
                                                .overlay(dividerColor)
                                                .padding(.leading, 16)
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Секция «Эффекты»
                        VStack(alignment: .leading, spacing: 8) {
                            sectionHeader("Эффекты")
                            
                            settingsCard {
                                VStack(spacing: 0) {
                                    effectToggleRow(title: "Сугробы", isOn: $snowdriftsEnabled)
                                    Divider().overlay(dividerColor).padding(.leading, 16)
                                    
                                    effectToggleRow(title: "Порывы ветра", isOn: $windEnabled)
                                    Divider().overlay(dividerColor).padding(.leading, 16)
                                    
                                    effectToggleRow(title: "Крупные снежинки", isOn: $largeFlakesEnabled)
                                    Divider().overlay(dividerColor).padding(.leading, 16)
                                    
                                    effectToggleRow(title: "Иней по краям", isOn: $frostEnabled)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 56)
                }
                
                // Анимированный зимний оверлей поверх всего интерфейса окна
                SnowOverlayView(
                    isEnabled: snowEnabled,
                    intensity: selectedIntensity,
                    windEnabled: windEnabled,
                    largeFlakesEnabled: largeFlakesEnabled,
                    frostEnabled: frostEnabled,
                    snowdriftsEnabled: snowdriftsEnabled
                )
            }
            .navigationTitle("Зимние настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.black.opacity(0.85), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
    
    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.footnote)
            .foregroundStyle(Color(white: 0.56))
            .padding(.leading, 16)
    }
    
    private func effectToggleRow(title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.body)
                .foregroundStyle(.white)
        }
        .tint(.green)
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }
    
    @ViewBuilder
    private func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack(alignment: .top) {
            content()
                .background(cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            
            if snowdriftsEnabled {
                CardSnowCapView()
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: snowdriftsEnabled)
    }
}

/// Синий квадрат с белой снежинкой и сугробом снизу
struct SnowAppIconView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.52, blue: 1.0),
                    Color(red: 0.03, green: 0.34, blue: 0.85)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Снежинка
            Image(systemName: "snowflake")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: -4)
            
            // Маленький сугроб снизу иконки
            BottomSnowdriftShape(offset: 0.25, amplitude: 3.5)
                .fill(.white)
                .frame(height: 15)
        }
        .frame(width: 52, height: 52)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    ContentView()
}
